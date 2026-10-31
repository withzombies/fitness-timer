import XCTest

/// Manual validation selects each Device Hub pose after launch, then taps Intervals to release checks.
final class PoseLayoutTests: XCTestCase {
    @MainActor func testEveryModeFitsCurrentPose() {
        continueAfterFailure = false
        let app = XCUIApplication.withCleanStore()
        // Lay out the haptics control that real iPhones show.
        app.launchArguments.append("-assumeHapticHardware")
        app.launch()
        let manual = ProcessInfo.processInfo.environment["POSE_VALIDATION"] == "manual"
        let count = manual ? Int(ProcessInfo.processInfo.environment["POSE_COUNT"] ?? "1") ?? 1 : 1
        for pose in 1 ... max(1, count) {
            if manual {
                app.buttons["mode.emom"].tap()
                print("Waiting for Device Hub pose \(pose)")
                let selected = NSPredicate { element, _ in (element as? XCUIElement)?.isSelected == true }
                expectation(for: selected, evaluatedWith: app.buttons["mode.intervals"])
                waitForExpectations(timeout: 120)
            }
            exerciseModes(in: app, pose: pose)
        }
    }

    @MainActor private func exerciseModes(in app: XCUIApplication, pose: Int) {
        for mode in ["intervals", "rest", "emom", "amrap"] {
            app.buttons["mode.\(mode)"].tap()
            let fields = mode == "intervals" ? ["work", "rest", "rounds"]
                : mode == "rest" ? ["rest"] : mode == "emom" ? ["work", "rounds"] : ["work"]
            for field in fields {
                for direction in ["decrease", "increase"] {
                    visible(app.buttons["\(field).\(direction)"], in: app, anchor: "timer.start")
                }
                let value = app.buttons["edit.\(field)"].value as? String
                app.buttons["\(field).increase"].tap()
                XCTAssertNotEqual(app.buttons["edit.\(field)"].value as? String, value)
                app.buttons["\(field).decrease"].tap()
                XCTAssertEqual(app.buttons["edit.\(field)"].value as? String, value)
            }
            visible(app.buttons["timer.start"], in: app, anchor: "timer.start")
            let position = app.buttons["timer.start"].frame
            primary(in: app, anchor: "timer.start").swipeUp()
            assertSameFrame(app.buttons["timer.start"].frame, position)
            app.buttons["timer.start"].tap()
            visible(app.buttons["timer.pause"], in: app, anchor: "timer.pause")
            expectation(for: NSPredicate(format: "value == %@", "Work"),
                        evaluatedWith: app.staticTexts["timer.phase"])
            waitForExpectations(timeout: 8)
            visible(app.staticTexts["timer.remaining"], in: app, anchor: "timer.pause")
            visible(app.buttons["timer.pause"], in: app, anchor: "timer.pause")
            if mode == "rest" {
                visible(app.buttons["timer.startRest"], in: app, anchor: "timer.pause")
            }
            if mode == "amrap" {
                visible(app.buttons["round.add"], in: app, anchor: "timer.pause")
                app.buttons["round.add"].tap()
                XCTAssertEqual(app.buttons["round.add"].value as? String, "1")
            }
            app.buttons["timer.pause"].tap()
            let time = app.staticTexts["timer.remaining"].value as? String
            let pausedPosition = app.buttons["timer.resume"].frame
            primary(in: app, anchor: "timer.resume").swipeUp()
            visible(app.buttons["timer.resume"], in: app, anchor: "timer.resume")
            assertSameFrame(app.buttons["timer.resume"].frame, pausedPosition)
            XCTAssertEqual(app.staticTexts["timer.remaining"].value as? String, time)
            let viewport = primary(in: app, anchor: "timer.resume").frame
            let capture = XCTAttachment(string: "Viewport: \(viewport)\nResume: \(pausedPosition)\nTime: \(time ?? "")")
            capture.name = "pose-\(pose)-\(mode)-layout"
            capture.lifetime = .keepAlways
            add(capture)
            app.buttons["timer.resume"].tap()
            XCTAssertTrue(app.buttons["timer.pause"].isHittable)
            app.buttons["timer.reset"].tap()
        }
    }

    @MainActor private func primary(in app: XCUIApplication, anchor: String) -> XCUIElement {
        app.scrollViews.containing(.button, identifier: anchor).firstMatch
    }

    @MainActor private func visible(_ element: XCUIElement, in app: XCUIApplication, anchor: String) {
        XCTAssertTrue(element.exists, element.identifier)
        XCTAssertTrue(element.isHittable, element.identifier)
        let viewport = primary(in: app, anchor: anchor).frame
        XCTAssertTrue(viewport.contains(element.frame), "\(element.identifier): \(element.frame) outside \(viewport)")
    }
}
