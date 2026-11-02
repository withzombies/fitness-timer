import XCTest

/// Runs the watch app in Spanish (Spain): translated text, durations in words and no overlap with the
/// pinned actions.
final class WatchSpanishLocalizationTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor func testWatchShowsSpanishTextAndDurations() {
        // Freezes the workout 201 seconds after the start: round 4 of 10 with 42 seconds left.
        let app = XCUIApplication.withCleanStore(language: "es", locale: "es_ES", elapsed: 201)
        app.launch()
        let emom = app.buttons["mode.emom"]
        XCTAssertTrue(emom.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["mode.rest"].label.contains("DESCANSO"), app.buttons["mode.rest"].label)
        emom.tap()
        let work = app.buttons["edit.work"]
        XCTAssertTrue(work.waitForExistence(timeout: 3))
        XCTAssertTrue(work.label.contains("Cada"), work.label)
        XCTAssertEqual(work.value as? String, "1 minuto")
        work.tap()
        XCTAssertEqual(app.staticTexts["setup.work"].value as? String, "1 minuto")
        XCTAssertEqual(app.buttons["work.increase"].label, "Aumentar Cada")
        app.buttons["setup.done"].tap()

        app.reveal(app.buttons["timer.start"]).tap()
        let phase = app.staticTexts["timer.phase"]
        app.waitForPhase("Trabajo", timeout: 8)
        let remaining = app.staticTexts["timer.remaining"]
        XCTAssertEqual(remaining.value as? String, "42 segundos")
        XCTAssertEqual(app.staticTexts["timer.round"].label, "Ronda 4 / 10")
        XCTAssertLessThanOrEqual(remaining.frame.maxY, app.buttons["timer.pause"].frame.minY)
        app.buttons["timer.pause"].tap()
        XCTAssertEqual(phase.value as? String, "En pausa")
        XCTAssertEqual(app.buttons["timer.resume"].label, "Reanudar")
    }
}
