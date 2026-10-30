import XCTest

final class WatchWorkoutTests: XCTestCase {
    @MainActor func testEveryModeStartsPausesResumesAndResets() {
        for mode in ["emom", "amrap", "rest", "intervals"] {
            let app = XCUIApplication()
            app.launch()
            let modeButton = app.buttons["mode.\(mode)"]
            if !modeButton.isHittable {
                app.swipeUp()
            }
            modeButton.tap()
            if mode == "rest" {
                for _ in 0 ..< 5 {
                    app.buttons["rest.decrease"].tap()
                }
            }
            let start = app.buttons["timer.start"]
            if !start.isHittable {
                app.swipeUp()
            }
            start.tap()
            let phase = app.staticTexts["timer.phase"]
            expectation(for: NSPredicate(format: "value == %@", "Work"),
                        evaluatedWith: phase)
            waitForExpectations(timeout: 8)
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
            screenshot.name = "watch-\(mode)"
            screenshot.lifetime = .keepAlways
            add(screenshot)
            app.buttons["timer.pause"].tap()
            XCTAssertEqual(phase.value as? String, "Paused")
            app.buttons["timer.resume"].tap()
            XCTAssertTrue(app.buttons["timer.pause"].exists)
            app.buttons["timer.reset"].tap()
            XCTAssertTrue(start.waitForExistence(timeout: 3))
            app.terminate()
        }
    }

    @MainActor func testEveryIntervalHasAVisibleCountdown() {
        let app = XCUIApplication()
        app.launch()
        let mode = app.buttons["mode.intervals"]
        if !mode.isHittable {
            app.swipeUp()
        }
        mode.tap()
        for field in ["work", "rest"] {
            for _ in 0 ..< 5 {
                let decrease = app.buttons["\(field).decrease"]
                if !decrease.isHittable {
                    app.swipeUp()
                }
                decrease.tap()
            }
        }
        let start = app.buttons["timer.start"]
        if !start.isHittable {
            app.swipeUp()
        }
        start.tap()
        let countdown = app.staticTexts["timer.countdown"]
        XCTAssertTrue(countdown.waitForExistence(timeout: 10))
        XCTAssertEqual(countdown.label, "Rest starts in")
        XCTAssertTrue(["3", "2", "1"].contains(app.staticTexts["timer.remaining"].value as? String ?? ""))
        expectation(for: NSPredicate(format: "value == %@", "Rest"),
                    evaluatedWith: app.staticTexts["timer.phase"])
        waitForExpectations(timeout: 5)
    }

    @MainActor func testAmrapRoundsCanBeAddedAndRemoved() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["mode.amrap"].tap()
        let start = app.buttons["timer.start"]
        if !start.isHittable {
            app.swipeUp()
        }
        start.tap()
        expectation(for: NSPredicate(format: "value == %@", "Work"),
                    evaluatedWith: app.staticTexts["timer.phase"])
        waitForExpectations(timeout: 8)
        app.buttons["round.add"].tap()
        XCTAssertEqual(app.buttons["round.add"].value as? String, "1")
        app.buttons["round.remove"].tap()
        XCTAssertEqual(app.buttons["round.add"].value as? String, "0")
    }
}
