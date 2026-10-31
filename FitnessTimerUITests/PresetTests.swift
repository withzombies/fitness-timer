import XCTest

final class PresetTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor func testSaveLoadStartRenameAndDeletePresets() {
        let app = XCUIApplication.withCleanStore()
        app.launch()
        app.buttons["mode.amrap"].tap()
        app.buttons["work.increase"].tap()
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "11 minutes")
        save(app, name: "Long AMRAP")
        XCTAssertTrue(app.buttons["preset.load.Long AMRAP"].label.contains("AMRAP · 11:00"))
        capture(app, "presets-list")
        app.buttons["presets.done"].tap()

        app.buttons["mode.emom"].tap()
        open(app)
        app.buttons["preset.load.Long AMRAP"].tap()
        XCTAssertTrue(app.staticTexts["setup.title"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["setup.title"].label, "AMRAP")
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "11 minutes")

        app.buttons["mode.emom"].tap()
        open(app)
        app.buttons["preset.start.Long AMRAP"].tap()
        XCTAssertTrue(app.buttons["timer.pause"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["presets.open"].exists)
        app.buttons["timer.reset"].tap()
        XCTAssertEqual(app.staticTexts["setup.title"].label, "AMRAP")
        XCTAssertEqual(app.buttons["edit.work"].value as? String, "11 minutes")

        open(app)
        app.buttons["preset.menu.Long AMRAP"].tap()
        app.buttons["preset.rename"].tap()
        enterName(app, "Cap 11")
        app.buttons["preset.saveName"].tap()
        XCTAssertTrue(app.buttons["preset.load.Cap 11"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["preset.load.Long AMRAP"].exists)

        app.buttons["presets.save"].tap()
        enterName(app, "cap 11 ")
        XCTAssertFalse(app.buttons["preset.saveName"].isEnabled)
        capture(app, "presets-duplicate-name")
        XCTAssertEqual(app.staticTexts["preset.problem"].label, "A preset with this name already exists.")
        enterName(app, "Second")
        app.buttons["preset.saveName"].tap()
        XCTAssertTrue(app.buttons["preset.load.Second"].waitForExistence(timeout: 3))

        app.buttons["preset.menu.Second"].tap()
        app.buttons["preset.delete"].tap()
        XCTAssertFalse(app.buttons["preset.load.Second"].waitForExistence(timeout: 1))

        app.buttons["preset.load.Cap 11"].swipeLeft()
        app.buttons["preset.swipeDelete"].tap()
        XCTAssertTrue(app.staticTexts["presets.empty"].waitForExistence(timeout: 3))
    }

    @MainActor func testPresetsRemainReachableAtAccessibilityTextSizes() {
        let app = XCUIApplication.withCleanStore()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        save(app, name: "Big")
        let start = app.buttons["preset.start.Big"]
        capture(app, "presets-accessibility")
        XCTAssertTrue(start.isHittable)
        XCTAssertTrue(app.buttons["preset.menu.Big"].isHittable)
        start.tap()
        XCTAssertTrue(app.buttons["timer.pause"].waitForExistence(timeout: 3))
    }

    @MainActor func testPresetsWorkInLandscape() {
        defer { XCUIDevice.shared.orientation = .portrait }
        let app = XCUIApplication.withCleanStore()
        app.launch()
        XCUIDevice.shared.orientation = .landscapeLeft
        waitForStableFrame(of: app.buttons["presets.open"])
        save(app, name: "Sideways")
        XCTAssertTrue(app.buttons["preset.start.Sideways"].isHittable)
        capture(app, "presets-landscape")
        app.buttons["preset.start.Sideways"].tap()
        XCTAssertTrue(app.buttons["timer.pause"].waitForExistence(timeout: 3))
    }

    @MainActor private func capture(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor private func open(_ app: XCUIApplication) {
        app.buttons["presets.open"].tap()
        XCTAssertTrue(app.buttons["presets.save"].waitForExistence(timeout: 3), app.debugDescription)
    }

    @MainActor private func save(_ app: XCUIApplication, name: String) {
        open(app)
        app.buttons["presets.save"].tap()
        enterName(app, name)
        app.buttons["preset.saveName"].tap()
        XCTAssertTrue(app.buttons["preset.load.\(name)"].waitForExistence(timeout: 3), app.debugDescription)
    }

    @MainActor private func enterName(_ app: XCUIApplication, _ name: String) {
        let field = app.textFields["preset.name"]
        XCTAssertTrue(field.waitForExistence(timeout: 3))
        // Tapping the trailing edge puts the cursor after the text, so the deletes clear all of it.
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.98, dy: 0.5)).tap()
        let current = field.value as? String ?? ""
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count) + name)
        XCTAssertEqual(field.value as? String, name)
    }

    @MainActor private func waitForStableFrame(of element: XCUIElement) {
        var previous = CGRect.null
        let stable = NSPredicate { object, _ in
            guard let element = object as? XCUIElement, element.exists else { return false }
            defer { previous = element.frame }
            return element.frame.equalTo(previous) && element.isHittable
        }
        expectation(for: stable, evaluatedWith: element)
        waitForExpectations(timeout: 5)
    }
}
