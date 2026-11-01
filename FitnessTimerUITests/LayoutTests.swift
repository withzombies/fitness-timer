import XCTest

final class LayoutTests: XCTestCase {
    @MainActor func testSetupSubtitleSupportsAccessibilityText() {
        let app = XCUIApplication.withCleanStore()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        let subtitle = app.staticTexts["setup.subtitle"]
        assertVisible(subtitle, in: app)
        XCTAssertEqual(subtitle.label, "Start a set on every interval")
        XCTAssertGreaterThan(subtitle.frame.height, 20)
    }
}

// One class per mode, so parallel test workers can rotate the modes at the same time.

final class RestRotationTests: XCTestCase {
    @MainActor func testRestFitsEveryRotationWithoutScrolling() {
        assertModeFitsEveryRotation("rest")
    }
}

final class EmomRotationTests: XCTestCase {
    @MainActor func testEmomFitsEveryRotationWithoutScrolling() {
        assertModeFitsEveryRotation("emom")
    }
}

final class AmrapRotationTests: XCTestCase {
    @MainActor func testAmrapFitsEveryRotationWithoutScrolling() {
        assertModeFitsEveryRotation("amrap")
    }
}

final class IntervalsRotationTests: XCTestCase {
    @MainActor func testIntervalsFitsEveryRotationWithoutScrolling() {
        assertModeFitsEveryRotation("intervals")
    }
}

final class PausedRotationTests: XCTestCase {
    @MainActor func testRotatingPausedWorkoutsPreservesTimeAndRounds() {
        continueAfterFailure = false
        defer { XCUIDevice.shared.orientation = .portrait }
        let app = XCUIApplication.withCleanStore()
        // Lay out the haptics control that real iPhones show.
        app.launchArguments.append("-assumeHapticHardware")
        app.launch()
        for mode in ["rest", "emom", "amrap", "intervals"] {
            app.buttons["mode.\(mode)"].tap()
            app.buttons["timer.start"].tap()
            expectation(for: NSPredicate(format: "value == %@", "Work"),
                        evaluatedWith: app.staticTexts["timer.phase"])
            waitForExpectations(timeout: 8)
            if mode == "amrap" {
                app.buttons["round.add"].tap()
            }
            app.buttons["timer.pause"].tap()
            let time = app.staticTexts["timer.remaining"].value as? String
            for orientation in supportedRotations {
                rotateAndWaitForLayout(orientation, in: app)
                XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, time)
                XCTAssertEqual(app.staticTexts["timer.phase"].value as? String, "Paused")
                assertVisible(app.buttons["timer.resume"], in: app)
                assertVisible(app.buttons["timer.reset"], in: app)
                if mode == "amrap" {
                    XCTAssertEqual(app.buttons["round.add"].value as? String, "1")
                }
            }
            app.buttons["timer.resume"].tap()
            // Under parallel load Pause replaces Resume a moment after the tap.
            expectation(for: NSPredicate(format: "hittable == true"), evaluatedWith: app.buttons["timer.pause"])
            waitForExpectations(timeout: 5)
            app.buttons["timer.reset"].tap()
        }
    }
}

final class CompletedRotationTests: XCTestCase {
    @MainActor func testCompletedWorkoutFitsEveryRotation() {
        continueAfterFailure = false
        defer { XCUIDevice.shared.orientation = .portrait }
        let app = XCUIApplication.withCleanStore()
        // Lay out the haptics control that real iPhones show.
        app.launchArguments.append("-assumeHapticHardware")
        app.launch()
        for _ in 0 ..< 3 {
            app.buttons["work.decrease"].tap()
        }
        for _ in 0 ..< 9 {
            app.buttons["rounds.decrease"].tap()
        }
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "15 seconds")
        XCTAssertEqual(app.buttons["edit.rounds"].value as? String, "1")
        app.buttons["timer.start"].tap()
        let caption = app.staticTexts["timer.caption"]
        XCTAssertTrue(caption.waitForExistence(timeout: 2))
        XCTAssertEqual(caption.label, "EMOM · 1 × 0:15")
        let completed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value ==[c] %@", "Complete"),
                                                  object: app.staticTexts["timer.phase"])
        XCTAssertEqual(XCTWaiter.wait(for: [completed], timeout: 25), .completed, app.debugDescription)
        XCTAssertEqual(caption.label, "EMOM · 1 × 0:15", app.debugDescription)
        for orientation in supportedRotations {
            rotateAndWaitForLayout(orientation, in: app)
            assertVisible(app.buttons["timer.start"], in: app)
            assertVisible(app.buttons["timer.reset"], in: app)
            XCTAssertEqual(caption.label, "EMOM · 1 × 0:15")
            let position = app.buttons["timer.reset"].frame
            app.swipeUp()
            assertSameFrame(app.buttons["timer.reset"].frame, position)
        }
    }
}

@MainActor
private extension XCTestCase {
    /// Setup, the running workout and the paused workout fit each supported orientation without scrolling, and
    /// pausing keeps the time and the Resume button still.
    func assertModeFitsEveryRotation(_ mode: String) {
        continueAfterFailure = false
        defer { XCUIDevice.shared.orientation = .portrait }
        let app = XCUIApplication.withCleanStore()
        // Lay out the haptics control that real iPhones show.
        app.launchArguments.append("-assumeHapticHardware")
        app.launch()
        app.buttons["mode.\(mode)"].tap()
        for orientation in supportedRotations {
            rotateAndWaitForLayout(orientation, in: app)
            let subtitle = app.staticTexts["setup.subtitle"]
            assertVisible(subtitle, in: app)
            XCTAssertFalse(subtitle.label.isEmpty)
            assertVisible(app.buttons["timer.start"], in: app)
            app.buttons["timer.start"].tap()
            let hittable = NSPredicate(format: "isHittable == true")
            expectation(for: hittable, evaluatedWith: app.buttons["timer.pause"])
            waitForExpectations(timeout: 3)
            assertVisible(app.buttons["timer.pause"], in: app)
            let phase = app.staticTexts["timer.phase"]
            expectation(for: NSPredicate(format: "value == %@", "Work"), evaluatedWith: phase)
            waitForExpectations(timeout: 8)
            assertVisible(app.buttons["timer.pause"], in: app)
            assertVisible(app.staticTexts["timer.remaining"], in: app)
            if mode == "rest" {
                assertVisible(app.buttons["timer.startRest"], in: app)
            }
            if mode == "amrap" {
                assertVisible(app.buttons["round.add"], in: app)
            }
            app.buttons["timer.pause"].tap()
            let time = app.staticTexts["timer.remaining"].value as? String
            let position = app.buttons["timer.resume"].frame
            app.swipeUp()
            XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, time)
            assertVisible(app.buttons["timer.resume"], in: app)
            assertSameFrame(app.buttons["timer.resume"].frame, position)
            app.buttons["timer.reset"].tap()
        }
    }
}
