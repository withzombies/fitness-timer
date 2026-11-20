import XCTest

@MainActor
extension XCUIApplication {
    /// An app that starts from built-in defaults and keeps no settings after the test.
    /// The arguments match `LaunchOptions` in the app. The timer runs ten times faster
    /// (`ScaledTimerClock`), so tests do not wait out real lead-ins and phases; pass `fastClock: false` for a test
    /// that inspects the three-second lead-in itself. `hapticHardware` makes the phone app show its haptics
    /// control on a simulator, which has no haptic engine. `elapsed` freezes the running clock at that many
    /// seconds for a still capture or single-workout control/layout checks that must not finish while querying UI.
    /// Tests that exercise timed transitions keep the advancing clock.
    static func withCleanStore(language: String = "en", locale: String = "en_US", fastClock: Bool = true,
                               hapticHardware: Bool = false, elapsed: Int? = nil) -> XCUIApplication
    {
        let app = localized(language: language, locale: locale)
        app.launchArguments.append("-inMemoryWorkoutStore")
        if fastClock {
            app.launchArguments += ["-uiTestClockScale", "10"]
        }
        if hapticHardware {
            app.launchArguments.append("-assumeHapticHardware")
        }
        if let elapsed {
            app.launchArguments += ["-storeScreenshotElapsedSeconds", "\(elapsed)"]
        }
        return app
    }

    /// An app with a fixed language and region, so text assertions do not depend on the simulator settings.
    /// It skips the launch sheet and system prompt for Health access
    /// (`LaunchOptions.skipsBackgroundAccessPrompt`), which would otherwise cover the screen on a fresh simulator,
    /// and plays cues at volume 0 (`LaunchOptions.mutesCueAudio`), so test runs are silent on the Mac's speakers.
    static func localized(language: String = "en", locale: String = "en_US") -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(\(language))", "-AppleLocale", locale,
                                "-skipBackgroundAccessPrompt", "-muteCueAudio"]
        return app
    }

    /// Waits until the `timer.phase` label shows `phase`, and fails at the caller's line when it does not.
    func waitForPhase(_ phase: String, timeout: TimeInterval,
                      file: StaticString = #filePath, line: UInt = #line)
    {
        let shown = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", phase),
                                              object: staticTexts["timer.phase"])
        if XCTWaiter.wait(for: [shown], timeout: timeout) != .completed {
            let current = staticTexts["timer.phase"].value as? String ?? "nothing"
            XCTFail("The phase is \(current), not \(phase), after \(timeout) seconds", file: file, line: line)
        }
    }
}
