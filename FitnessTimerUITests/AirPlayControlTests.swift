import XCTest

/// The AirPlay picker sits with the cue buttons on the setup and running screens, and the setup screen says how to
/// put the timer itself on a TV, because an app cannot start Screen Mirroring.
final class AirPlayControlTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor func testDoubledIntervalSetupKeepsMirroringHintOnScreen() {
        let app = XCUIApplication.withCleanStore()
        app.launchArguments += ["-NSDoubleLocalizedStrings", "YES", "-assumeHapticHardware"]
        app.launch()
        app.buttons["mode.intervals"].tap()
        assertVisible(app.staticTexts["airplay.hint"], in: app)
        assertVisible(app.buttons["timer.start"], in: app)
    }

    @MainActor func testDoubledIntervalWorkoutKeepsControlsOnScreen() {
        let app = XCUIApplication.withCleanStore()
        app.launchArguments += ["-NSDoubleLocalizedStrings", "YES", "-assumeHapticHardware"]
        app.launch()
        app.buttons["mode.intervals"].tap()
        app.buttons["timer.start"].tap()
        XCTAssertTrue(app.staticTexts["timer.remaining"].waitForExistence(timeout: 8))
        // Let the lead-in finish before checking the running header and controls.
        expectation(for: NSPredicate(format: "exists == true"), evaluatedWith:
            app.descendants(matching: .any)["airplay.picker"])
        waitForExpectations(timeout: 8)
        assertVisible(app.buttons["timer.reset"], in: app)
        assertVisible(app.buttons["timer.pause"], in: app)
    }

    @MainActor func testAirPlayPickerSitsBesideTheCueButtons() {
        let app = XCUIApplication.withCleanStore()
        app.launchArguments.append("-assumeHapticHardware")
        app.launch()
        let picker = app.descendants(matching: .any)["airplay.picker"]
        XCTAssertTrue(picker.waitForExistence(timeout: 5), app.debugDescription)
        assertVisible(picker, in: app)
        XCTAssertEqual(picker.label, "Show on TV")
        let hint = app.staticTexts["airplay.hint"]
        XCTAssertTrue(hint.exists)
        XCTAssertEqual(hint.label, "To show the timer on a TV, open Control Center and choose Screen Mirroring.")
        assertVisible(hint, in: app)

        app.buttons["mode.intervals"].tap()
        app.buttons["timer.start"].tap()
        expectation(for: NSPredicate(format: "value == %@", "Work"), evaluatedWith: app.staticTexts["timer.phase"])
        waitForExpectations(timeout: 8)
        assertVisible(picker, in: app)
        XCTAssertFalse(hint.exists, "The hint belongs to the setup screen")
        app.buttons["timer.reset"].tap()
    }
}
