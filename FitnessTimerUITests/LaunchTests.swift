import XCTest

final class LaunchTests: XCTestCase {
    @MainActor func testNewIntervalShowsCountdownBeforeStarting() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.buttons["mode.intervals"].tap()
        for field in ["work", "rest"] {
            app.buttons["edit.\(field)"].tap()
            let duration = app.textFields[field == "work" ? "setup.workSeconds" : "setup.restSeconds"]
            duration.tap()
            let current = duration.value as? String ?? ""
            duration.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count) + "5")
            app.buttons["setup.done"].tap()
        }
        let start = app.buttons["timer.start"]
        if !start.isHittable {
            app.swipeUp()
        }
        start.tap()
        let remaining = app.staticTexts["timer.remaining"]
        let prompt = app.staticTexts["timer.countdown"]
        XCTAssertTrue(prompt.waitForExistence(timeout: 10))
        XCTAssertEqual(prompt.label, "Rest starts in")
        XCTAssertTrue(["3 seconds", "2 seconds", "1 second"].contains(remaining.value as? String ?? ""))
        expectation(for: NSPredicate(format: "value == %@", "Rest"),
                    evaluatedWith: app.staticTexts["timer.phase"])
        waitForExpectations(timeout: 5)
    }

    @MainActor func testInvalidInputDisablesStart() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.buttons["edit.work"].tap()
        let duration = app.textFields["setup.workSeconds"]
        duration.tap()
        let current = duration.value as? String ?? ""
        duration.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count))
        XCTAssertTrue(app.otherElements["setup.error"].exists || app.staticTexts["setup.error"].exists)
        app.buttons["setup.done"].tap()
        XCTAssertFalse(app.buttons["timer.start"].isEnabled)
    }

    @MainActor func testAppLaunches() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        XCTAssertTrue(app.staticTexts["setup.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["setup.title"].label, "EMOM")
        XCTAssertTrue(app.buttons["timer.start"].exists)
    }

    @MainActor func testEveryModeCanBeConfiguredStartedPausedAndReset() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        for mode in ["emom", "amrap", "rest", "intervals"] {
            app.buttons["mode.\(mode)"].tap()
            app.buttons[mode == "rest" ? "edit.rest" : "edit.work"].tap()
            let duration = app.textFields[mode == "rest" ? "setup.restSeconds" : "setup.workSeconds"]
            XCTAssertTrue(duration.waitForExistence(timeout: 3))
            duration.tap()
            let current = duration.value as? String ?? ""
            let seconds = mode == "rest" ? "15" : "60"
            duration.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count) + seconds)
            app.buttons["setup.done"].tap()
            let start = app.buttons["timer.start"]
            if !start.isHittable {
                app.swipeUp()
            }
            start.tap()
            let pause = app.buttons["timer.pause"]
            XCTAssertTrue(pause.waitForExistence(timeout: 3))
            let phase = app.staticTexts["timer.phase"]
            let expectedPhase = "Work"
            expectation(for: NSPredicate(format: "value == %@", expectedPhase), evaluatedWith: phase)
            waitForExpectations(timeout: 7)
            if mode == "rest" {
                let rest = app.buttons["timer.startRest"]
                if !rest.isHittable {
                    app.swipeUp()
                }
                rest.tap()
                XCTAssertEqual(phase.value as? String, "Rest")
                expectation(for: NSPredicate(format: "value == %@", "Work"), evaluatedWith: phase)
                waitForExpectations(timeout: 20)
                XCTAssertTrue(app.buttons["timer.startRest"].exists)
            }
            let screenshot = XCTAttachment(screenshot: app.screenshot())
            screenshot.name = "\(mode)-running"
            screenshot.lifetime = .keepAlways
            add(screenshot)
            pause.tap()
            XCTAssertEqual((app.staticTexts["timer.phase"].value as? String)?.lowercased(), "paused")
            app.buttons["timer.resume"].tap()
            XCTAssertTrue(pause.exists)
            app.buttons["timer.reset"].tap()
            XCTAssertTrue(start.waitForExistence(timeout: 3))
        }
    }

    @MainActor func testAmrapRoundControls() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.buttons["mode.amrap"].tap()
        app.buttons["timer.start"].tap()
        let phase = app.staticTexts["timer.phase"]
        expectation(for: NSPredicate(format: "value == %@", "Work"), evaluatedWith: phase)
        waitForExpectations(timeout: 6)
        app.buttons["round.add"].tap()
        XCTAssertEqual(app.buttons["round.add"].value as? String, "1")
        app.buttons["round.remove"].tap()
        XCTAssertEqual(app.buttons["round.add"].value as? String, "0")
    }

    @MainActor func testRotationPreservesPausedSession() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.buttons["timer.start"].tap()
        app.buttons["timer.pause"].tap()
        let remaining = app.staticTexts["timer.remaining"].value as? String
        defer { XCUIDevice.shared.orientation = .portrait }
        for orientation in [UIDeviceOrientation.landscapeLeft, .landscapeRight, .portraitUpsideDown, .portrait] {
            rotateAndWaitForLayout(orientation, in: app)
            XCTAssertEqual((app.staticTexts["timer.phase"].value as? String)?.lowercased(), "paused")
            XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, remaining)
            XCTAssertTrue(app.buttons["timer.resume"].isHittable)
        }
    }
}
