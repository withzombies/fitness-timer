import XCTest

/// "Go again" on the completion screen has the same `timer.restart` identifier on the phone and the watch, so one
/// test vocabulary covers both apps.
final class CompletionRestartTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor func testGoAgainRestartsTheFinishedWorkout() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.buttons["mode.intervals"].tap()
        // Five rounds of 5 + 5 seconds take about five seconds on the fast clock: long enough to see the restart.
        for field in ["work", "rest"] {
            let decrease = app.buttons["\(field).decrease"]
            while decrease.isEnabled {
                reach(decrease, in: app).tap()
            }
        }
        reach(app.buttons["timer.start"], in: app).tap()
        app.waitForPhase("Complete", timeout: 20)

        reach(app.buttons["timer.restart"], in: app).tap()
        XCTAssertTrue(app.buttons["timer.pause"].waitForExistence(timeout: 3))
        XCTAssertNotEqual(app.staticTexts["timer.phase"].value as? String, "Complete")
    }
}
