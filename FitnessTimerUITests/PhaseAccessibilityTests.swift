import XCTest

final class PhaseAccessibilityTests: XCTestCase {
    @MainActor func testEnglishPhaseValuesKeepTheirSemanticCase() {
        assertPhaseValues(language: "en", locale: "en_US", work: "Work", paused: "Paused")
    }

    @MainActor func testSpanishPhaseValuesKeepTheirSemanticCase() {
        assertPhaseValues(language: "es", locale: "es_ES", work: "Trabajo", paused: "En pausa")
    }

    @MainActor private func assertPhaseValues(language: String, locale: String, work: String, paused: String) {
        continueAfterFailure = false
        let app = XCUIApplication.withCleanStore(language: language, locale: locale)
        app.launch()
        for mode in ["intervals", "rest", "emom", "amrap"] {
            app.buttons["mode.\(mode)"].tap()
            app.buttons["timer.start"].tap()
            let phase = app.staticTexts["timer.phase"]
            expectation(for: NSPredicate(format: "value == %@", work), evaluatedWith: phase)
            waitForExpectations(timeout: 8)
            XCTAssertEqual(phase.value as? String, work, mode)
            app.buttons["timer.pause"].tap()
            XCTAssertEqual(phase.value as? String, paused, mode)
            app.buttons["timer.reset"].tap()
        }
    }
}
