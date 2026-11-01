import XCTest

/// Runs the watch app once per script family: Latin with long words (German), Cyrillic (Russian) and CJK
/// (Japanese). Barlow has no Cyrillic or CJK glyphs, so those labels use the system fallback font. The mode
/// list, the setup and the running actions must stay on screen, hittable and clear of the timer.
/// Shared helpers; each test is its own class so parallel workers can run them at the same time.
class WatchLanguageLayoutTestCase: XCTestCase {
    fileprivate struct Language {
        let code: String
        let locale: String
        let rest: String
        let work: String
    }

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor fileprivate func exercise(_ language: Language) {
        for mode in ["amrap", "rest", "intervals"] {
            let app = XCUIApplication.withCleanStore(language: language.code, locale: language.locale)
            app.launch()
            let modeButton = app.buttons["mode.\(mode)"]
            // The list can exist while the launch animation still covers the screen; taps then do nothing.
            let ready = NSPredicate(format: "isHittable == true")
            expectation(for: ready, evaluatedWith: app.buttons["mode.emom"])
            waitForExpectations(timeout: 10)
            // A watch list creates rows only near the screen, so scroll before looking for a lower row.
            for _ in 0 ..< 3 where !modeButton.exists {
                app.swipeUp()
            }
            XCTAssertTrue(modeButton.waitForExistence(timeout: 2), "\(mode) row not found")
            if mode == "amrap" {
                XCTAssertTrue(app.buttons["mode.rest"].label.contains(language.rest), app.buttons["mode.rest"].label)
            }
            scrollIntoView(modeButton, in: app)
            assertInsideWindow(modeButton, in: app)
            modeButton.tap()
            let start = app.buttons["timer.start"]
            XCTAssertTrue(start.waitForExistence(timeout: 3))
            scrollIntoView(start, in: app)
            assertInsideWindow(start, in: app)
            start.tap()
            expectation(for: NSPredicate(format: "value == %@", language.work),
                        evaluatedWith: app.staticTexts["timer.phase"])
            waitForExpectations(timeout: 8)
            let pause = app.buttons["timer.pause"]
            assertInsideWindow(pause, in: app)
            XCTAssertLessThanOrEqual(app.staticTexts["timer.remaining"].frame.maxY, pause.frame.minY)
            let actions = ["amrap": "round.add", "rest": "timer.startRest"]
            if let identifier = actions[mode] {
                let action = app.buttons[identifier]
                assertInsideWindow(action, in: app)
                // The action shares the bottom row with pause; a wrapped title would make it taller.
                XCTAssertLessThanOrEqual(action.frame.height, pause.frame.height + 1, action.label)
            }
            app.terminate()
        }
    }

    /// Four mode rows do not fit a small watch in any language, so the list scrolls. A row that is only partly
    /// visible is still hittable; scroll until the whole row is on screen, then check it.
    @MainActor fileprivate func scrollIntoView(_ element: XCUIElement, in app: XCUIApplication) {
        let window = app.windows.firstMatch.frame
        for _ in 0 ..< 3 where !window.contains(element.frame) {
            app.swipeUp()
        }
    }

    @MainActor fileprivate func assertInsideWindow(_ element: XCUIElement, in app: XCUIApplication,
                                                   file: StaticString = #filePath, line: UInt = #line)
    {
        XCTAssertTrue(element.isHittable, "\(element.identifier) not hittable", file: file, line: line)
        let window = app.windows.firstMatch.frame
        XCTAssertTrue(window.contains(element.frame), "\(element.identifier): \(element.frame) outside \(window)",
                      file: file, line: line)
    }
}

final class WatchGermanLayoutTests: WatchLanguageLayoutTestCase {
    @MainActor func testGermanFitsTheWatch() {
        exercise(Language(code: "de", locale: "de_DE", rest: "ERHOLUNG", work: "Belastung"))
    }
}

final class WatchRussianLayoutTests: WatchLanguageLayoutTestCase {
    @MainActor func testRussianFitsTheWatch() {
        exercise(Language(code: "ru", locale: "ru_RU", rest: "ОТДЫХ", work: "Нагрузка"))
    }
}

final class WatchJapaneseLayoutTests: WatchLanguageLayoutTestCase {
    @MainActor func testJapaneseFitsTheWatch() {
        exercise(Language(code: "ja", locale: "ja_JP", rest: "休憩", work: "運動"))
    }
}
