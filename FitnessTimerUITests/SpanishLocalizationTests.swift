import XCTest

/// Runs the app in Spanish (Spain). Checks translated text and durations in words for VoiceOver.
/// `LanguageLayoutTests` checks that the longer Spanish strings do not push controls off screen.
final class SpanishTextAndDurationTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor func testSetupAndRunningScreensShowSpanishTextAndDurations() {
        let app = XCUIApplication.withCleanStore(language: "es", locale: "es_ES")
        // Freezes the workout 201 seconds after the start: round 4 of 10 with 42 seconds left.
        app.launchArguments += ["-storeScreenshotElapsedSeconds", "201"]
        app.launch()
        let subtitle = app.staticTexts["setup.subtitle"]
        XCTAssertTrue(subtitle.waitForExistence(timeout: 5))
        XCTAssertEqual(subtitle.label, "Empieza una serie en cada intervalo")
        XCTAssertEqual(app.staticTexts["setup.title"].label, "EMOM")
        XCTAssertEqual(app.buttons["mode.intervals"].label, "INTERVALOS")
        XCTAssertEqual(app.buttons["edit.work"].label, "Editar Cada")
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "1 minuto")
        XCTAssertEqual(app.staticTexts["setup.summary"].label, "Cada 1 minuto durante 10 rondas")
        XCTAssertEqual(app.buttons["timer.start"].label, "EMPEZAR")

        app.buttons["timer.start"].tap()
        let phase = app.staticTexts["timer.phase"]
        expectation(for: NSPredicate(format: "value == %@", "Trabajo"), evaluatedWith: phase)
        waitForExpectations(timeout: 8)
        XCTAssertEqual(phase.label, "Ronda 4 de 10")
        XCTAssertEqual(app.staticTexts["timer.remaining"].label, "Tiempo restante")
        XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, "42 segundos")
        app.buttons["timer.pause"].tap()
        XCTAssertEqual(phase.value as? String, "En pausa")
        XCTAssertEqual(app.buttons["timer.resume"].label, "REANUDAR")
    }
}

final class SpanishAccentedFontTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    /// Barlow covers Latin Extended, so accented Spanish letters render in the app font, not a fallback.
    @MainActor func testAccentedTextRendersInTheAppFont() {
        let app = XCUIApplication.withCleanStore(language: "es", locale: "es_ES", fastClock: false)
        app.launch()
        app.buttons["mode.intervals"].tap()
        let subtitle = app.staticTexts["setup.subtitle"]
        XCTAssertTrue(subtitle.waitForExistence(timeout: 5))
        XCTAssertEqual(subtitle.label, "Alterna trabajo y recuperación")
        app.buttons["timer.start"].tap()
        let phase = app.staticTexts["timer.phase"]
        expectation(for: NSPredicate(format: "value == %@", "Prepárate"), evaluatedWith: phase)
        waitForExpectations(timeout: 3)
    }
}
