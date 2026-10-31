import XCTest

/// Double Tap (index finger and thumb) presses the primary action of each watch screen, so a person mid-set can run
/// the timer one-handed. Every control stays tappable; the gesture is a shortcut.
///
/// These tests need a paired Apple Watch Series 9 or later. On the watchOS 27.2 simulator `perform(handGesture:)`
/// completes, but no app receives the gesture (see `plans/active/watch-double-tap/context.md`), so the tests skip
/// there instead of failing. `PrimaryActionTests` covers the choice of control in every state on every platform.
final class WatchDoubleTapTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
        #if targetEnvironment(simulator)
        throw XCTSkip("The watchOS simulator does not deliver Double Tap to apps; run on a Series 9 or later.")
        #endif
    }

    @MainActor func testDoubleTapStartsPausesAndResumes() {
        let app = launch(mode: "emom")
        doubleTap()
        XCTAssertTrue(app.buttons["timer.pause"].waitForExistence(timeout: 3), "Start")
        waitForPhase("Work", in: app)
        doubleTap()
        XCTAssertTrue(app.buttons["timer.resume"].waitForExistence(timeout: 3), "Pause")
        doubleTap()
        XCTAssertTrue(app.buttons["timer.pause"].waitForExistence(timeout: 3), "Resume")
    }

    @MainActor func testDoubleTapCountsAmrapRounds() {
        let app = launch(mode: "amrap")
        app.buttons["timer.start"].tap()
        waitForPhase("Work", in: app)
        doubleTap()
        expectation(for: NSPredicate(format: "value == %@", "1"), evaluatedWith: app.buttons["round.add"])
        waitForExpectations(timeout: 3)
    }

    @MainActor func testDoubleTapStartsRestBetweenSets() {
        let app = launch(mode: "rest")
        app.buttons["timer.start"].tap()
        waitForPhase("Work", in: app)
        doubleTap()
        waitForPhase("Rest", in: app)
        doubleTap()
        XCTAssertTrue(app.buttons["timer.resume"].waitForExistence(timeout: 3), "Pause during rest")
    }

    @MainActor func testDoubleTapReturnsFromTheFinishToSetup() {
        let app = launch(mode: "emom", elapsed: 605)
        app.buttons["timer.start"].tap()
        waitForPhase("Complete", in: app)
        doubleTap()
        XCTAssertTrue(app.buttons["timer.start"].waitForExistence(timeout: 3), "Edit workout")
    }

    @MainActor private func launch(mode: String, elapsed: Int? = nil) -> XCUIApplication {
        let app = XCUIApplication.withCleanStore()
        if let elapsed {
            app.launchArguments += ["-storeScreenshotElapsedSeconds", "\(elapsed)"]
        }
        app.launch()
        // The list can exist while the launch animation still covers the screen; taps then do nothing.
        expectation(for: NSPredicate(format: "isHittable == true"), evaluatedWith: app.buttons["mode.emom"])
        waitForExpectations(timeout: 10)
        let row = app.buttons["mode.\(mode)"]
        for _ in 0 ..< 3 where !row.isHittable {
            app.swipeUp()
        }
        row.tap()
        XCTAssertTrue(app.buttons["timer.start"].waitForExistence(timeout: 3))
        return app
    }

    @MainActor private func doubleTap() {
        XCUIDevice.shared.perform(handGesture: .doubleTap)
    }

    @MainActor private func waitForPhase(_ phase: String, in app: XCUIApplication) {
        expectation(for: NSPredicate(format: "value == %@", phase), evaluatedWith: app.staticTexts["timer.phase"])
        waitForExpectations(timeout: 8)
    }
}
