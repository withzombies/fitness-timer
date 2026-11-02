import XCTest

/// Captures the Apple Watch screens for the App Store, frozen at the moments on the design canvas.
/// Run via the FitnessTimerWatchStore test plan from Scripts/store_screenshots.sh, once per App Store language
/// (see `StoreLanguage`).
final class WatchStoreScreenshotTests: XCTestCase {
    private var language = StoreLanguage.all[0]

    override func setUpWithError() throws {
        continueAfterFailure = false
        language = try XCTUnwrap(StoreLanguage.current, "STORE_LANGUAGE is not an App Store language")
    }

    @MainActor func testSetup() {
        let app = launch(elapsed: nil)
        app.buttons["mode.emom"].tap()
        XCTAssertTrue(app.buttons["timer.start"].waitForExistence(timeout: 3))
        capture(app, "store-watch-setup")
    }

    @MainActor func testEmom() {
        let app = launch(elapsed: 201)
        start(app, mode: "emom", phase: language.work)
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, language.spoken(seconds: 42))
        capture(app, "store-watch-emom")
    }

    @MainActor func testAmrap() {
        let app = launch(elapsed: 159)
        start(app, mode: "amrap", phase: language.work)
        for _ in 0 ..< 7 {
            app.buttons["round.add"].tap()
        }
        XCTAssertEqual(app.buttons["round.add"].value as? String, "7")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, language.spoken(seconds: 444))
        // Let the numeric text transition on the round counter finish before the capture.
        _ = XCTWaiter.wait(for: [expectation(description: "animations settle")], timeout: 0.8)
        capture(app, "store-watch-amrap")
    }

    @MainActor func testIntervalsRest() {
        let app = launch(elapsed: 162)
        start(app, mode: "intervals", phase: language.rest)
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, language.spoken(seconds: 21))
        capture(app, "store-watch-intervals")
    }

    @MainActor private func launch(elapsed: Int?) -> XCUIApplication {
        let app = XCUIApplication.withCleanStore(language: language.code, locale: language.locale)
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

    /// Keeps a named screenshot in the result bundle for Scripts/store_screenshots.sh to export.
    @MainActor private func capture(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
