import XCTest

/// Uses the real store on purpose: the test needs values to survive a relaunch.
/// It changes whatever an earlier run stored, so the outcome does not depend on it. The ± buttons set the value
/// because XCUITest can stop a wheel a row off under parallel load; `DurationWheelTests` covers the wheels.
final class PersistenceTests: XCTestCase {
    @MainActor func testSetupAndSoundSurviveRelaunch() {
        continueAfterFailure = false
        let app = XCUIApplication.localized()
        app.launch()
        app.buttons["mode.intervals"].tap()
        let work = app.buttons["edit.work"]
        let before = work.value as? String
        let increase = app.buttons["work.increase"]
        (increase.isEnabled ? increase : app.buttons["work.decrease"]).tap()
        let stored = work.value as? String
        XCTAssertNotEqual(stored, before)
        app.buttons["mode.emom"].tap()
        app.buttons["mode.intervals"].tap()
        XCTAssertEqual(work.value as? String, stored)
        let sound = app.buttons["sound.toggle"]
        sound.tap()
        let soundLabel = sound.label

        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["setup.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["setup.title"].label, "INTERVALS")
        XCTAssertTrue(app.buttons["mode.intervals"].isSelected)
        XCTAssertEqual(app.buttons["edit.work"].value as? String, stored)
        XCTAssertEqual(app.buttons["sound.toggle"].label, soundLabel)
    }

    @MainActor func testRunningWorkoutIsNotRestored() {
        let app = XCUIApplication.localized()
        app.launch()
        app.buttons["mode.emom"].tap()
        app.buttons["timer.start"].tap()
        XCTAssertTrue(app.buttons["timer.pause"].waitForExistence(timeout: 3))
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["timer.start"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["timer.pause"].exists)
    }
}
