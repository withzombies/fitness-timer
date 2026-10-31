import XCTest

final class LayoutTests: XCTestCase {
    @MainActor func testAllModesFitEveryRotationWithoutScrolling() {
        continueAfterFailure = false
        defer { XCUIDevice.shared.orientation = .portrait }
        let app = XCUIApplication.withCleanStore()
        // Lay out the haptics control that real iPhones show.
        app.launchArguments.append("-assumeHapticHardware")
        app.launch()
        for orientation in [UIDeviceOrientation.landscapeLeft, .landscapeRight, .portrait, .portraitUpsideDown] {
            rotate(orientation, in: app)
            for mode in ["rest", "emom", "amrap", "intervals"] {
                app.buttons["mode.\(mode)"].tap()
                let subtitle = app.staticTexts["setup.subtitle"]
                assertVisible(subtitle, in: app)
                XCTAssertFalse(subtitle.label.isEmpty)
                assertVisible(app.buttons["timer.start"], in: app)
                app.buttons["timer.start"].tap()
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
        XCUIDevice.shared.orientation = .portrait
    }

    @MainActor func testSetupSubtitleSupportsAccessibilityText() {
        let app = XCUIApplication.withCleanStore()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        let subtitle = app.staticTexts["setup.subtitle"]
        assertVisible(subtitle, in: app)
        XCTAssertEqual(subtitle.label, "Start a set on every interval")
        XCTAssertGreaterThan(subtitle.frame.height, 20)
    }

    @MainActor private func rotate(_ orientation: UIDeviceOrientation, in app: XCUIApplication) {
        XCUIDevice.shared.orientation = orientation
        var previousFrame = CGRect.null
        let predicate = NSPredicate { object, _ in
            guard let element = object as? XCUIElement else { return false }
            let frame = element.frame
            defer { previousFrame = frame }
            let stable = abs(frame.minX - previousFrame.minX) < 0.01
                && abs(frame.minY - previousFrame.minY) < 0.01
                && abs(frame.width - previousFrame.width) < 0.01
                && abs(frame.height - previousFrame.height) < 0.01
            return stable && frame.minX > -0.01 && frame.minY > -0.01
        }
        expectation(for: predicate, evaluatedWith: app.scrollViews.firstMatch)
        waitForExpectations(timeout: 5)
    }

    @MainActor private func assertVisible(_ element: XCUIElement, in app: XCUIApplication) {
        XCTAssertTrue(element.exists)
        XCTAssertTrue(element.isHittable)
        let viewport = app.scrollViews.firstMatch.frame
        XCTAssertTrue(viewport.contains(element.frame), "\(element.identifier): \(element.frame) outside \(viewport)")
    }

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
            for orientation in [UIDeviceOrientation.landscapeLeft, .landscapeRight, .portraitUpsideDown, .portrait] {
                rotate(orientation, in: app)
                XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, time)
                XCTAssertEqual(app.staticTexts["timer.phase"].value as? String, "Paused")
                assertVisible(app.buttons["timer.resume"], in: app)
                assertVisible(app.buttons["timer.reset"], in: app)
                if mode == "amrap" {
                    XCTAssertEqual(app.buttons["round.add"].value as? String, "1")
                }
            }
            app.buttons["timer.resume"].tap()
            XCTAssertTrue(app.buttons["timer.pause"].isHittable)
            app.buttons["timer.reset"].tap()
        }
    }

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
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "0:15")
        XCTAssertEqual(app.buttons["edit.rounds"].value as? String, "1")
        app.buttons["timer.start"].tap()
        XCTAssertTrue(app.staticTexts["EMOM · 1 × 0:15"].waitForExistence(timeout: 2))
        let completed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value ==[c] %@", "Complete"),
                                                  object: app.staticTexts["timer.phase"])
        XCTAssertEqual(XCTWaiter.wait(for: [completed], timeout: 25), .completed, app.debugDescription)
        XCTAssertTrue(app.staticTexts["EMOM · 1 × 0:15"].exists, app.debugDescription)
        for orientation in [UIDeviceOrientation.landscapeLeft, .landscapeRight, .portraitUpsideDown, .portrait] {
            rotate(orientation, in: app)
            assertVisible(app.buttons["timer.start"], in: app)
            assertVisible(app.buttons["timer.reset"], in: app)
            XCTAssertTrue(app.staticTexts["EMOM · 1 × 0:15"].exists)
            let position = app.buttons["timer.reset"].frame
            app.swipeUp()
            assertSameFrame(app.buttons["timer.reset"].frame, position)
        }
    }
}
