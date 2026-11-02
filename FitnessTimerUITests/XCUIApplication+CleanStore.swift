import XCTest

@MainActor
extension XCUIApplication {
    /// An app that starts from built-in defaults and keeps no settings after the test.
    /// The argument matches `InMemoryWorkoutStore.launchArgument` in the app. The timer runs ten times faster
    /// (`ScaledTimerClock`), so tests do not wait out real lead-ins and phases; pass `fastClock: false` for a test
    /// that inspects the three-second lead-in itself.
    static func withCleanStore(language: String = "en", locale: String = "en_US",
                               fastClock: Bool = true) -> XCUIApplication
    {
        let app = localized(language: language, locale: locale)
        app.launchArguments.append("-inMemoryWorkoutStore")
        if fastClock {
            app.launchArguments += ["-uiTestClockScale", "10"]
        }
        return app
    }

    /// An app with a fixed language and region, so text assertions do not depend on the simulator settings.
    /// It skips the launch sheet and system prompt for Health access (`HealthWorkoutAccess.skipArgument`), which
    /// would otherwise cover the screen on a fresh simulator, and plays cues at volume 0
    /// (`AudioCuePlayer.muteArgument`), so test runs are silent on the Mac's speakers.
    static func localized(language: String = "en", locale: String = "en_US") -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(\(language))", "-AppleLocale", locale,
                                "-skipBackgroundAccessPrompt", "-muteCueAudio"]
        return app
    }
}
