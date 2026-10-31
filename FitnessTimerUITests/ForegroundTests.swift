import XCTest

/// The app's combined scene phase drives the session. After a trip to the Home Screen the running clock must
/// resume, or a display that relies on the session would freeze.
final class ForegroundTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor func testRunningClockResumesAfterReturningFromTheHomeScreen() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.buttons["mode.rest"].tap()
        app.buttons["timer.start"].tap()
        let phase = app.staticTexts["timer.phase"]
        expectation(for: NSPredicate(format: "value == %@", "Work"), evaluatedWith: phase)
        waitForExpectations(timeout: 8)

        XCUIDevice.shared.press(.home)
        XCTAssertTrue(app.wait(for: .runningBackground, timeout: 5))
        app.activate()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))

        let remaining = app.staticTexts["timer.remaining"]
        XCTAssertTrue(remaining.waitForExistence(timeout: 3))
        let before = remaining.value as? String
        expectation(for: NSPredicate(format: "value != %@", before ?? ""), evaluatedWith: remaining)
        waitForExpectations(timeout: 4)
    }
}
