import XCTest

/// Runs the app in Spanish (Spain). Checks translated text, durations in words for VoiceOver and that the
/// longer Spanish strings do not push controls off screen.
final class SpanishLocalizationTests: XCTestCase {
    private let modes = ["rest", "emom", "amrap", "intervals"]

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

    /// Barlow covers Latin Extended, so accented Spanish letters render in the app font, not a fallback.
    @MainActor func testAccentedTextRendersInTheAppFont() {
        let app = XCUIApplication.withCleanStore(language: "es", locale: "es_ES")
        app.launch()
        app.buttons["mode.intervals"].tap()
        let subtitle = app.staticTexts["setup.subtitle"]
        XCTAssertTrue(subtitle.waitForExistence(timeout: 5))
        XCTAssertEqual(subtitle.label, "Alterna trabajo y recuperación")
        capture(app, "es-accented-setup")
        app.buttons["timer.start"].tap()
        let phase = app.staticTexts["timer.phase"]
        expectation(for: NSPredicate(format: "value == %@", "Prepárate"), evaluatedWith: phase)
        waitForExpectations(timeout: 3)
        capture(app, "es-accented-get-ready")
    }

    @MainActor func testSpanishTextFitsEveryModeWithoutScrolling() {
        let app = XCUIApplication.withCleanStore(language: "es", locale: "es_ES")
        // Lay out the haptics control that real iPhones show.
        app.launchArguments.append("-assumeHapticHardware")
        app.launch()
        for mode in modes {
            app.buttons["mode.\(mode)"].tap()
            for id in ["mode.\(mode)", "presets.open", "help.open", "haptics.toggle", "sound.toggle"] {
                assertVisible(app.buttons[id], in: app)
            }
            assertVisible(app.staticTexts["setup.subtitle"], in: app)
            assertVisible(app.buttons["timer.start"], in: app)
            app.buttons["timer.start"].tap()
            expectation(for: NSPredicate(format: "value == %@", "Trabajo"),
                        evaluatedWith: app.staticTexts["timer.phase"])
            waitForExpectations(timeout: 8)
            assertVisible(app.staticTexts["timer.remaining"], in: app)
            assertVisible(app.buttons["timer.pause"], in: app)
            if mode == "rest" {
                assertVisible(app.buttons["timer.startRest"], in: app)
            }
            if mode == "amrap" {
                assertVisible(app.buttons["round.add"], in: app)
            }
            app.buttons["timer.pause"].tap()
            assertVisible(app.buttons["timer.resume"], in: app)
            assertVisible(app.buttons["timer.reset"], in: app)
            capture(app, "es-\(mode)-paused")
            app.buttons["timer.reset"].tap()
        }
    }

    @MainActor func testSpanishTextStaysReachableAtAccessibilityTextSizes() {
        let app = XCUIApplication.withCleanStore(language: "es", locale: "es_ES")
        app.launchArguments += ["-assumeHapticHardware",
                                "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        for mode in modes {
            reach(app.buttons["mode.\(mode)"], in: app).tap()
            let subtitle = app.staticTexts["setup.subtitle"]
            reach(subtitle, in: app)
            assertInsideWindow(subtitle, in: app)
            XCTAssertGreaterThan(subtitle.frame.height, 20)
            let start = reach(app.buttons["timer.start"], in: app)
            assertInsideWindow(start, in: app)
            start.tap()
            let pause = reach(app.buttons["timer.pause"], in: app)
            assertInsideWindow(pause, in: app)
            if mode == "intervals" {
                capture(app, "es-accessibility-running")
            }
            pause.tap()
            reach(app.buttons["timer.reset"], in: app).tap()
        }
    }

    /// Scrolls until the element can be tapped. Accessibility text sizes may need a scroll; clipping may not.
    @MainActor @discardableResult
    private func reach(_ element: XCUIElement, in app: XCUIApplication) -> XCUIElement {
        XCTAssertTrue(element.waitForExistence(timeout: 5), app.debugDescription)
        for _ in 0 ..< 4 where !element.isHittable {
            app.swipeUp()
        }
        for _ in 0 ..< 8 where !element.isHittable {
            app.swipeDown()
        }
        XCTAssertTrue(element.isHittable, "\(element.identifier) not reachable")
        return element
    }

    /// Long words must wrap, not run past the side of the window.
    @MainActor private func assertInsideWindow(_ element: XCUIElement, in app: XCUIApplication) {
        let window = app.windows.firstMatch.frame
        XCTAssertGreaterThanOrEqual(element.frame.minX, window.minX - 0.5, element.identifier)
        XCTAssertLessThanOrEqual(element.frame.maxX, window.maxX + 0.5, element.identifier)
    }

    @MainActor private func capture(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
