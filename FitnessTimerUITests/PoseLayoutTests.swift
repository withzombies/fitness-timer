import XCTest

/// Manual validation selects each Device Hub pose after launch, then taps Intervals to release checks.
final class PoseLayoutTests: XCTestCase {
    @MainActor func testEveryModeFitsCurrentPose() {
        continueAfterFailure = false
        // Lay out the haptics control that real iPhones show.
        let app = XCUIApplication.withCleanStore(hapticHardware: true)
        app.launch()
        let manual = ProcessInfo.processInfo.environment["POSE_VALIDATION"] == "manual"
        let count = manual ? Int(ProcessInfo.processInfo.environment["POSE_COUNT"] ?? "1") ?? 1 : 1
        for pose in 1 ... max(1, count) {
            if manual {
                app.buttons["mode.emom"].tap()
                print("Waiting for Device Hub pose \(pose)")
                let selected = NSPredicate { element, _ in (element as? XCUIElement)?.isSelected == true }
                expectation(for: selected, evaluatedWith: app.buttons["mode.intervals"])
                waitForExpectations(timeout: 120)
            }
            exerciseModes(in: app)
        }
    }

    @MainActor private func exerciseModes(in app: XCUIApplication) {
        for mode in timerModes {
            app.buttons["mode.\(mode)"].tap()
            let fields = mode == "intervals" ? ["work", "rest", "rounds"]
                : mode == "rest" ? ["rest"] : mode == "emom" ? ["work", "rounds"] : ["work"]
            for field in fields {
                for direction in ["decrease", "increase"] {
                    assertVisible(app.buttons["\(field).\(direction)"], in: app)
                }
                let value = app.buttons["edit.\(field)"].value as? String
                app.buttons["\(field).increase"].tap()
                XCTAssertNotEqual(app.buttons["edit.\(field)"].value as? String, value)
                app.buttons["\(field).decrease"].tap()
                XCTAssertEqual(app.buttons["edit.\(field)"].value as? String, value)
            }
            assertVisible(app.buttons["timer.start"], in: app)
            let position = app.buttons["timer.start"].frame
            app.scrollView(containing: app.buttons["timer.start"]).swipeUp()
            assertSameFrame(app.buttons["timer.start"].frame, position)
            app.buttons["timer.start"].tap()
            assertVisible(app.buttons["timer.pause"], in: app)
            app.waitForPhase("Work", timeout: 8)
            assertVisible(app.staticTexts["timer.remaining"], in: app)
            assertVisible(app.buttons["timer.pause"], in: app)
            if mode == "rest" {
                assertVisible(app.buttons["timer.startRest"], in: app)
            }
            if mode == "amrap" {
                assertVisible(app.buttons["round.add"], in: app)
                app.buttons["round.add"].tap()
                XCTAssertEqual(app.buttons["round.add"].value as? String, "1")
            }
            app.buttons["timer.pause"].tap()
            let time = app.staticTexts["timer.remaining"].value as? String
            let pausedPosition = app.buttons["timer.resume"].frame
            app.scrollView(containing: app.buttons["timer.resume"]).swipeUp()
            assertVisible(app.buttons["timer.resume"], in: app)
            assertSameFrame(app.buttons["timer.resume"].frame, pausedPosition)
            XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, time)
            app.buttons["timer.resume"].tap()
            XCTAssertTrue(app.buttons["timer.pause"].isHittable)
            app.buttons["timer.reset"].tap()
        }
    }
}
