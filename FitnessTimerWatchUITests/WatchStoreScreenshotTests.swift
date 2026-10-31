import XCTest

/// Captures the Apple Watch screens for the App Store, frozen at the moments on the design canvas.
/// Run via the FitnessTimerWatchStore scheme from Scripts/store_screenshots.sh.
final class WatchStoreScreenshotTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor func testSetup() {
        let app = launch(elapsed: nil)
        app.buttons["mode.emom"].tap()
        XCTAssertTrue(app.buttons["timer.start"].waitForExistence(timeout: 3))
        capture(app, name: "store-watch-setup")
    }

    @MainActor func testEmom() {
        let app = launch(elapsed: 201)
        start(app, mode: "emom", phase: "Work")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, "42 seconds")
        capture(app, name: "store-watch-emom")
    }

    @MainActor func testAmrap() {
        let app = launch(elapsed: 159)
        start(app, mode: "amrap", phase: "Work")
        for _ in 0 ..< 7 {
            app.buttons["round.add"].tap()
        }
        XCTAssertEqual(app.buttons["round.add"].value as? String, "7")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, "7 minutes, 24 seconds")
        // Let the numeric text transition on the round counter finish before the capture.
        _ = XCTWaiter.wait(for: [expectation(description: "animations settle")], timeout: 0.8)
        capture(app, name: "store-watch-amrap")
    }

    @MainActor func testIntervalsRest() {
        let app = launch(elapsed: 162)
        start(app, mode: "intervals", phase: "Rest")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, "21 seconds")
        capture(app, name: "store-watch-intervals")
    }

    @MainActor private func launch(elapsed: Int?) -> XCUIApplication {
        let app = XCUIApplication.withCleanStore()
        if let elapsed {
            app.launchArguments += ["-storeScreenshotElapsedSeconds", "\(elapsed)"]
        }
        app.launch()
        return app
    }

    @MainActor private func start(_ app: XCUIApplication, mode: String, phase: String) {
        let row = app.buttons["mode.\(mode)"]
        if !row.isHittable {
            app.swipeUp()
        }
        row.tap()
        let start = app.buttons["timer.start"]
        if !start.isHittable {
            app.swipeUp()
        }
        start.tap()
        expectation(for: NSPredicate(format: "value == %@", phase), evaluatedWith: app.staticTexts["timer.phase"])
        waitForExpectations(timeout: 8)
    }
}
