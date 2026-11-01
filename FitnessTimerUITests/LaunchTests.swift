import XCTest

final class LaunchTests: XCTestCase {
    @MainActor func testNewIntervalShowsCountdownBeforeStarting() {
        let app = XCUIApplication.withCleanStore(fastClock: false)
        app.launch()
        app.buttons["mode.intervals"].tap()
        for field in ["work", "rest"] {
            app.setDuration(field, minutes: 0, seconds: 5)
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

    @MainActor func testAppLaunches() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        XCTAssertTrue(app.staticTexts["setup.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["setup.title"].label, "EMOM")
        XCTAssertTrue(app.buttons["timer.start"].exists)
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
}

final class EmomLifecycleTests: XCTestCase {
    @MainActor func testEmomCanBeConfiguredStartedPausedAndReset() {
        assertModeLifecycle("emom")
    }
}

final class AmrapLifecycleTests: XCTestCase {
    @MainActor func testAmrapCanBeConfiguredStartedPausedAndReset() {
        assertModeLifecycle("amrap")
    }
}

final class RestLifecycleTests: XCTestCase {
    @MainActor func testRestCanBeConfiguredStartedPausedAndReset() {
        assertModeLifecycle("rest")
    }
}

final class IntervalsLifecycleTests: XCTestCase {
    @MainActor func testIntervalsCanBeConfiguredStartedPausedAndReset() {
        assertModeLifecycle("intervals")
    }
}

@MainActor
private extension XCTestCase {
    /// Edit the main duration, start, pause, resume and reset one mode; Rest also completes a recovery.
    func assertModeLifecycle(_ mode: String) {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.buttons["mode.\(mode)"].tap()
        if mode == "rest" {
            app.setDuration("rest", minutes: 0, seconds: 15)
        } else {
            app.setDuration("work", minutes: 1, seconds: mode == "amrap" ? nil : 0)
        }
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
        pause.tap()
        XCTAssertEqual((app.staticTexts["timer.phase"].value as? String)?.lowercased(), "paused")
        app.buttons["timer.resume"].tap()
        XCTAssertTrue(pause.exists)
        app.buttons["timer.reset"].tap()
        XCTAssertTrue(start.waitForExistence(timeout: 3))
    }
}
