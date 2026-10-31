import XCTest

/// Uses the real store on purpose: the test needs values to survive a relaunch.
/// It sets absolute values, so the outcome does not depend on what an earlier run stored.
final class PersistenceTests: XCTestCase {
    @MainActor func testSetupAndSoundSurviveRelaunch() {
        continueAfterFailure = false
        let app = XCUIApplication.localized()
        app.launch()
        app.buttons["mode.intervals"].tap()
        let work = app.buttons["edit.work"]
        let seconds = work.value as? String == "45 seconds" ? "50" : "45"
        work.tap()
        let field = app.textFields["setup.workSeconds"]
        field.tap()
        let current = field.value as? String ?? ""
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count) + seconds)
        app.buttons["setup.done"].tap()
        app.buttons["mode.emom"].tap()
        app.buttons["mode.intervals"].tap()
        XCTAssertEqual(work.value as? String, "\(seconds) seconds")
        let sound = app.buttons["sound.toggle"]
        sound.tap()
        let soundLabel = sound.label

        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["setup.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["setup.title"].label, "INTERVALS")
        XCTAssertTrue(app.buttons["mode.intervals"].isSelected)
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "\(seconds) seconds")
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
