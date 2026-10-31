import UIKit
import XCTest

/// Captures the real screens that Scripts/store_screenshots.sh composes into App Store screenshots.
/// Each test freezes the workout at the moment shown on the design canvas and asserts the digits,
/// so a capture is also a regression test for the running layout. Run via the FitnessTimerStore scheme.
final class StoreScreenshotTests: XCTestCase {
    @MainActor private var isPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor func testModes() throws {
        try XCTSkipIf(isPad, "phone slot only")
        let app = launch(elapsed: nil)
        XCTAssertEqual(app.staticTexts["setup.title"].label, "EMOM")
        store(app, "modes")
    }

    @MainActor func testEmom() throws {
        try XCTSkipIf(isPad, "phone slot only")
        let app = launch(elapsed: 201)
        start(app, mode: "emom")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, "42 seconds")
        store(app, "emom")
    }

    @MainActor func testAmrap() throws {
        try XCTSkipIf(isPad, "phone slot only")
        let app = launch(elapsed: 159)
        start(app, mode: "amrap")
        for _ in 0 ..< 7 {
            app.buttons["round.add"].tap()
        }
        XCTAssertEqual(app.buttons["round.add"].value as? String, "7")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, "7 minutes, 24 seconds")
        settle()
        store(app, "amrap")
    }

    @MainActor func testIntervals() throws {
        try XCTSkipIf(isPad, "phone slot only")
        let app = launch(elapsed: 135)
        start(app, mode: "intervals")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, "18 seconds")
        store(app, "intervals")
    }

    @MainActor func testRestMuted() throws {
        try XCTSkipIf(isPad, "phone slot only")
        let app = launch(elapsed: 3)
        app.buttons["mode.rest"].tap()
        app.buttons["sound.toggle"].tap()
        start(app, mode: nil)
        app.buttons["timer.startRest"].tap()
        XCTAssertEqual(app.staticTexts["timer.phase"].value as? String, "Rest")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, "1 minute, 30 seconds")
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
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, "3 seconds")
        store(app, "ipad-emom")
    }

    @MainActor private func launch(elapsed: Int?) -> XCUIApplication {
        let app = XCUIApplication.withCleanStore()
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
        expectation(for: NSPredicate(format: "value == %@", "Work"), evaluatedWith: app.staticTexts["timer.phase"])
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

    @MainActor private func store(_: XCUIApplication, _ id: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = "store-\(id)"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
