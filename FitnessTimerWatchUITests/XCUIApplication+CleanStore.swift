import XCTest

@MainActor
extension XCUIApplication {
    /// An app that starts from built-in defaults and keeps no settings after the test.
    /// The argument matches `InMemoryWorkoutStore.launchArgument` in the app.
    static func withCleanStore() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("-inMemoryWorkoutStore")
        return app
    }
}
