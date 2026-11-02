import XCTest

/// Shared helpers; each test is its own class so parallel workers can run them at the same time.
class WatchWorkoutTestCase: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor fileprivate func configureRecovery(_ app: XCUIApplication) {
        app.buttons["edit.rest"].tap()
        for _ in 0 ..< 5 {
            app.buttons["rest.decrease"].tap()
        }
        app.buttons["setup.done"].tap()
    }
}

final class WatchPinnedActionsTests: WatchWorkoutTestCase {
    @MainActor func testTimerDoesNotOverlapPinnedActions() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.openMode("emom")
        app.buttons["timer.start"].tap()
        app.waitForPhase("Work", timeout: 8)
        XCTAssertLessThanOrEqual(app.staticTexts["timer.remaining"].frame.maxY,
                                 app.buttons["timer.pause"].frame.minY)
        let progress = app.descendants(matching: .any).matching(identifier: "timer.progress").firstMatch
        XCTAssertGreaterThan(progress.frame.height, 0)
        XCTAssertLessThanOrEqual(progress.frame.maxY, app.buttons["timer.pause"].frame.minY)
    }
}

final class WatchIntervalEditorTests: WatchWorkoutTestCase {
    @MainActor func testIntervalEditorRetainsEachAdjustment() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.openMode("intervals")
        app.buttons["edit.work"].tap()
        XCTAssertTrue(app.buttons["work.increase"].waitForExistence(timeout: 3))
        for expected in ["35 seconds", "40 seconds", "45 seconds"] {
            app.buttons["work.increase"].coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: 0.5)).tap()
            XCTAssertEqual(app.staticTexts["setup.work"].value as? String, expected)
        }
        app.buttons["work.decrease"].coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5)).tap()
        XCTAssertEqual(app.staticTexts["setup.work"].value as? String, "40 seconds")
        XCTAssertGreaterThanOrEqual(app.buttons["work.increase"].frame.height, 44)
        app.buttons["setup.done"].tap()
        app.buttons["edit.work"].tap()
        XCTAssertEqual(app.staticTexts["setup.work"].value as? String, "40 seconds")
        app.buttons["setup.done"].tap()
        for field in ["rest", "rounds"] {
            app.reveal(app.buttons["edit.\(field)"]).tap()
            let expected = field == "rest" ? "35 seconds" : "6"
            app.buttons["\(field).increase"].tap()
            XCTAssertEqual(app.staticTexts["setup.\(field)"].value as? String, expected)
            XCUIDevice.shared.rotateDigitalCrown(delta: 10, velocity: .init(rawValue: 20))
            XCTAssertTrue(app.buttons["\(field).increase"].waitForExistence(timeout: 2))
            XCUIDevice.shared.rotateDigitalCrown(delta: -10, velocity: .init(rawValue: 20))
            app.buttons["setup.done"].tap()
        }
    }
}

final class WatchCrownEditorTests: WatchWorkoutTestCase {
    @MainActor func testCrownEditorClampsAtBounds() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.openMode("emom")
        app.buttons["edit.rounds"].tap()
        XCUIDevice.shared.rotateDigitalCrown(delta: 50, velocity: .init(rawValue: 20))
        XCTAssertEqual(app.staticTexts["setup.rounds"].value as? String, "99")
        XCTAssertFalse(app.buttons["rounds.increase"].isEnabled)
        XCUIDevice.shared.rotateDigitalCrown(delta: -50, velocity: .init(rawValue: 20))
        XCTAssertEqual(app.staticTexts["setup.rounds"].value as? String, "1")
        XCTAssertFalse(app.buttons["rounds.decrease"].isEnabled)
    }
}

final class WatchCompletionTests: WatchWorkoutTestCase {
    @MainActor func testCompletionRestartsAndReturnsToSetup() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.openMode("emom")
        for (field, count) in [("work", 3), ("rounds", 9)] {
            app.buttons["edit.\(field)"].tap()
            for _ in 0 ..< count {
                app.buttons["\(field).decrease"].tap()
            }
            app.buttons["setup.done"].tap()
        }
        app.buttons["timer.start"].tap()
        app.waitForPhase("Complete", timeout: 25)
        app.buttons["timer.restart"].tap()
        XCTAssertTrue(app.buttons["timer.pause"].waitForExistence(timeout: 3))
        app.buttons.matching(identifier: "timer.controls").firstMatch.tap()
        app.reveal(app.buttons["timer.reset"]).tap()
        XCTAssertTrue(app.buttons["timer.start"].waitForExistence(timeout: 3))
    }
}

final class WatchModeSwitchAfterCompletionTests: WatchWorkoutTestCase {
    @MainActor func testNextModeOpensOnSetupAfterACompletedSession() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.openMode("emom")
        for (field, count) in [("work", 3), ("rounds", 9)] {
            app.buttons["edit.\(field)"].tap()
            for _ in 0 ..< count {
                app.buttons["\(field).decrease"].tap()
            }
            app.buttons["setup.done"].tap()
        }
        app.buttons["timer.start"].tap()
        app.waitForPhase("Complete", timeout: 25)
        app.navigationBars.buttons.firstMatch.tap()
        app.openMode("amrap")
        XCTAssertTrue(app.buttons["timer.start"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["timer.restart"].exists)
    }
}

final class WatchAccessibilityEditorTests: WatchWorkoutTestCase {
    @MainActor func testAccessibilityEditorAndPrimaryActionRemainReachable() {
        let app = XCUIApplication.withCleanStore()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName",
                                "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        app.openMode("emom")
        app.reveal(app.buttons["edit.work"]).tap()
        XCTAssertTrue(app.buttons["work.increase"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["work.increase"].isHittable)
        XCTAssertTrue(app.buttons["setup.done"].isHittable)
        app.buttons["setup.done"].tap()
        app.buttons["timer.start"].tap()
        XCTAssertTrue(app.buttons["timer.pause"].isHittable)
    }
}

final class WatchModeLifecycleTests: WatchWorkoutTestCase {
    @MainActor func testEveryModeStartsPausesResumesAndResets() {
        for mode in ["emom", "amrap", "rest", "intervals"] {
            let app = XCUIApplication.withCleanStore()
            app.launch()
            app.openMode(mode)
            if mode == "rest" {
                configureRecovery(app)
            }
            let start = app.reveal(app.buttons["timer.start"])
            start.tap()
            let phase = app.staticTexts["timer.phase"]
            app.waitForPhase("Work", timeout: 8)
            if mode == "rest" {
                app.reveal(app.buttons["timer.startRest"]).tap()
                XCTAssertEqual(phase.value as? String, "Rest")
                app.waitForPhase("Work", timeout: 20)
                XCTAssertTrue(app.buttons["timer.startRest"].exists)
            }
            app.buttons["timer.pause"].tap()
            XCTAssertEqual(phase.value as? String, "Paused")
            app.buttons["timer.resume"].tap()
            XCTAssertTrue(app.buttons["timer.pause"].exists)
            app.buttons.matching(identifier: "timer.controls").firstMatch.tap()
            app.reveal(app.buttons["timer.reset"]).tap()
            XCTAssertTrue(start.waitForExistence(timeout: 3))
            app.terminate()
        }
    }
}

final class WatchCountdownTests: WatchWorkoutTestCase {
    @MainActor func testEveryIntervalHasAVisibleCountdown() {
        let app = XCUIApplication.withCleanStore(fastClock: false)
        app.launch()
        app.openMode("intervals")
        for field in ["work", "rest"] {
            app.buttons["edit.\(field)"].tap()
            for _ in 0 ..< 5 {
                app.reveal(app.buttons["\(field).decrease"]).tap()
            }
            app.buttons["setup.done"].tap()
        }
        app.reveal(app.buttons["timer.start"]).tap()
        let countdown = app.staticTexts["timer.countdown"]
        XCTAssertTrue(countdown.waitForExistence(timeout: 10))
        XCTAssertEqual(countdown.label, "Rest starts in")
        XCTAssertTrue(["3 seconds", "2 seconds", "1 second"]
            .contains(app.staticTexts["timer.remaining"].value as? String ?? ""))
        app.waitForPhase("Rest", timeout: 5)
    }
}

final class WatchAmrapRoundTests: WatchWorkoutTestCase {
    @MainActor func testAmrapRoundsCanBeAddedAndRemoved() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.openMode("amrap")
        app.reveal(app.buttons["timer.start"]).tap()
        app.waitForPhase("Work", timeout: 8)
        app.buttons["round.add"].tap()
        XCTAssertEqual(app.buttons["round.add"].value as? String, "1")
        app.buttons.matching(identifier: "timer.controls").firstMatch.tap()
        app.reveal(app.buttons["round.remove"]).tap()
        if !app.buttons["timer.show"].isHittable {
            app.swipeDown()
        }
        app.buttons["timer.show"].tap()
        XCTAssertEqual(app.buttons["round.add"].value as? String, "0")
    }
}

final class WatchCueToggleTests: WatchWorkoutTestCase {
    @MainActor func testHapticsAndSoundToggleIndependently() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.openMode("emom")
        XCTAssertTrue(app.buttons["timer.start"].waitForExistence(timeout: 5))
        app.buttons["timer.start"].tap()
        XCTAssertTrue(app.buttons["timer.pause"].waitForExistence(timeout: 5))
        app.buttons.matching(identifier: "timer.controls").firstMatch.tap()
        let haptics = app.buttons["haptics.toggle"]
        let sound = app.buttons["sound.toggle"]
        app.reveal(haptics)
        XCTAssertEqual(haptics.label, "Turn off haptics")
        XCTAssertEqual(sound.label, "Mute sound")
        haptics.tap()
        XCTAssertEqual(haptics.label, "Turn on haptics")
        XCTAssertEqual(sound.label, "Mute sound")
        sound.tap()
        XCTAssertEqual(sound.label, "Enable sound")
        XCTAssertEqual(haptics.label, "Turn on haptics")
        app.reveal(app.buttons["timer.reset"]).tap()
    }
}

/// Uses the real store on purpose: the test needs values to survive a relaunch.
final class WatchPersistenceTests: XCTestCase {
    @MainActor func testOpenModeAndConfigurationSurviveRelaunch() {
        continueAfterFailure = false
        let app = XCUIApplication.localized()
        app.launch()
        returnToModeList(app)
        app.openMode("intervals")
        app.reveal(app.buttons["edit.rounds"]).tap()
        let rounds = app.staticTexts["setup.rounds"]
        let direction = rounds.value as? String == "99" ? "decrease" : "increase"
        app.buttons["rounds.\(direction)"].tap()
        let expected = rounds.value as? String
        app.buttons["setup.done"].tap()

        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["edit.work"].waitForExistence(timeout: 5))
        app.reveal(app.buttons["edit.rounds"]).tap()
        XCTAssertEqual(app.staticTexts["setup.rounds"].value as? String, expected)
        app.buttons["setup.done"].tap()
        returnToModeList(app)

        app.terminate()
        app.launch()
        app.waitForModeList()
    }

    @MainActor private func returnToModeList(_ app: XCUIApplication) {
        guard !app.buttons["mode.emom"].waitForExistence(timeout: 3) else { return }
        app.navigationBars.buttons.firstMatch.tap()
        app.waitForModeList()
    }
}
