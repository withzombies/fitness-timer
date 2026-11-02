import UIKit
import XCTest

/// Captures the real screens that Scripts/store_screenshots.sh composes into App Store screenshots.
/// Each test freezes the workout at the moment shown on the design canvas and asserts the digits,
/// so a capture is also a regression test for the running layout. Run via the FitnessTimerStore test plan,
/// once per App Store language (see `StoreLanguage`).
final class StoreScreenshotTests: XCTestCase {
    private var language = StoreLanguage.all[0]

    @MainActor private var isPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }

    /// Scripts/store_screenshots.sh sets `TEST_RUNNER_STORE_DEVICE=duo` for the iPhone Duo run, which it opens first.
    private var isDuo: Bool {
        ProcessInfo.processInfo.environment["STORE_DEVICE"] == "duo"
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
        language = try XCTUnwrap(StoreLanguage.current, "STORE_LANGUAGE is not an App Store language")
    }

    @MainActor func testModes() throws {
        try XCTSkipIf(isPad || isDuo, "phone slot only")
        let app = launch(elapsed: nil)
        XCTAssertEqual(app.staticTexts["setup.title"].label, "EMOM")
        store(app, "modes")
    }

    @MainActor func testEmom() throws {
        try XCTSkipIf(isPad || isDuo, "phone slot only")
        let app = launch(elapsed: 201)
        start(app, mode: "emom")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, language.spoken(seconds: 42))
        store(app, "emom")
    }

    @MainActor func testAmrap() throws {
        try XCTSkipIf(isPad || isDuo, "phone slot only")
        let app = launch(elapsed: 159)
        start(app, mode: "amrap")
        for _ in 0 ..< 7 {
            app.buttons["round.add"].tap()
        }
        XCTAssertEqual(app.buttons["round.add"].value as? String, "7")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, language.spoken(seconds: 444))
        settle()
        store(app, "amrap")
    }

    @MainActor func testIntervals() throws {
        try XCTSkipIf(isPad || isDuo, "phone slot only")
        let app = launch(elapsed: 135)
        start(app, mode: "intervals")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, language.spoken(seconds: 18))
        store(app, "intervals")
    }

    @MainActor func testRestMuted() throws {
        try XCTSkipIf(isPad || isDuo, "phone slot only")
        let app = launch(elapsed: 3)
        app.buttons["mode.rest"].tap()
        app.buttons["sound.toggle"].tap()
        start(app, mode: nil)
        app.buttons["timer.startRest"].tap()
        XCTAssertEqual(app.staticTexts["timer.phase"].value as? String, language.rest)
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, language.spoken(seconds: 90))
        XCTAssertTrue(app.staticTexts["timer.muted"].exists)
        store(app, "rest")
    }

    @MainActor func testIpadEmomLandscape() throws {
        try XCTSkipUnless(isPad, "iPad slot only")
        defer { XCUIDevice.shared.orientation = .portrait }
        let app = launch(elapsed: 420)
        XCUIDevice.shared.orientation = .landscapeLeft
        waitForStableLayout(app)
        start(app, mode: "emom")
        // The final three seconds of a round show the bare countdown digit.
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, language.spoken(seconds: 3))
        store(app, "ipad-emom")
    }

    @MainActor func testDuoEmom() throws {
        try XCTSkipUnless(isDuo, "iPhone Duo slot only")
        let app = launch(elapsed: 201)
        start(app, mode: "emom")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, language.spoken(seconds: 42))
        store(app, "duo-emom")
    }

    @MainActor func testDuoAmrap() throws {
        try XCTSkipUnless(isDuo, "iPhone Duo slot only")
        let app = launch(elapsed: 159)
        start(app, mode: "amrap")
        for _ in 0 ..< 7 {
            app.buttons["round.add"].tap()
        }
        XCTAssertEqual(app.buttons["round.add"].value as? String, "7")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, language.spoken(seconds: 444))
        settle()
        store(app, "duo-amrap")
    }

    @MainActor func testDuoIntervals() throws {
        try XCTSkipUnless(isDuo, "iPhone Duo slot only")
        let app = launch(elapsed: 135)
        start(app, mode: "intervals")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, language.spoken(seconds: 18))
        store(app, "duo-intervals")
    }

    @MainActor private func launch(elapsed: Int?) -> XCUIApplication {
        let app = XCUIApplication.withCleanStore(language: language.code, locale: language.locale)
        if let elapsed {
            app.launchArguments += ["-storeScreenshotElapsedSeconds", "\(elapsed)"]
        }
        // Simulators report no haptic hardware; real iPhones show the haptics button, iPads do not.
        if !isPad {
            app.launchArguments.append("-assumeHapticHardware")
        }
        app.launch()
        XCTAssertTrue(app.staticTexts["setup.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["haptics.toggle"].exists, !isPad)
        return app
    }

    @MainActor private func start(_ app: XCUIApplication, mode: String?) {
        if let mode {
            app.buttons["mode.\(mode)"].tap()
        }
        let start = app.buttons["timer.start"]
        if !start.isHittable {
            app.swipeUp()
        }
        start.tap()
        let working = NSPredicate(format: "value == %@", language.work)
        expectation(for: working, evaluatedWith: app.staticTexts["timer.phase"])
        waitForExpectations(timeout: 8)
    }

    @MainActor private func waitForStableLayout(_ app: XCUIApplication) {
        var previousFrame = CGRect.null
        let predicate = NSPredicate { object, _ in
            guard let element = object as? XCUIElement else { return false }
            let frame = element.frame
            defer { previousFrame = frame }
            return frame.equalTo(previousFrame) && frame.width > frame.height
        }
        expectation(for: predicate, evaluatedWith: app.scrollViews.firstMatch)
        waitForExpectations(timeout: 5)
    }

    /// Lets the numeric text transition on the round counter finish before the capture.
    @MainActor private func settle() {
        _ = XCTWaiter.wait(for: [expectation(description: "animations settle")], timeout: 0.8)
    }

    /// An open iPhone Duo shows the app on its larger inner display; XCUIScreen.main is the outer one, which is off.
    @MainActor private func innerDisplayScreenshot() -> XCUIScreenshot {
        let area = { (shot: XCUIScreenshot) in shot.image.size.width * shot.image.size.height }
        return XCUIScreen.screens.map { $0.screenshot() }.max { area($0) < area($1) } ?? XCUIScreen.main.screenshot()
    }

    @MainActor private func store(_: XCUIApplication, _ id: String) {
        let attachment = XCTAttachment(screenshot: isDuo ? innerDisplayScreenshot() : XCUIScreen.main.screenshot())
        attachment.name = "store-\(id)"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
