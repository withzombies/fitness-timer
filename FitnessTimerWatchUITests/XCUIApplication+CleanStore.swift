import XCTest

@MainActor
extension XCUIApplication {
    /// An app that starts from built-in defaults and keeps no settings after the test.
    /// The argument matches `InMemoryWorkoutStore.launchArgument` in the app.
    static func withCleanStore(language: String = "en", locale: String = "en_US") -> XCUIApplication {
        let app = localized(language: language, locale: locale)
        app.launchArguments.append("-inMemoryWorkoutStore")
        return app
    }

    /// An app with a fixed language and region, so text assertions do not depend on the simulator settings.
    static func localized(language: String = "en", locale: String = "en_US") -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(\(language))", "-AppleLocale", locale]
        return app
    }
}
