import XCTest

/// The orientations the app supports on this device. iPhone apps do not rotate upside down
/// (`UISupportedInterfaceOrientations`), so a rotation there would change nothing; iPad adds it.
@MainActor var supportedRotations: [UIDeviceOrientation] {
    let rotations: [UIDeviceOrientation] = [.landscapeLeft, .landscapeRight, .portrait]
    return UIDevice.current.userInterfaceIdiom == .pad ? rotations + [.portraitUpsideDown] : rotations
}

extension XCTestCase {
    /// Accessibility frames can differ by fractions of a point after layout settles.
    /// Check every component so scrolling and resizing still fail the assertion.
    func assertSameFrame(_ frame: CGRect, _ old: CGRect, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(frame.minX, old.minX, accuracy: 0.5, "Horizontal movement", file: file, line: line)
        XCTAssertEqual(frame.minY, old.minY, accuracy: 0.5, "Vertical movement", file: file, line: line)
        XCTAssertEqual(frame.width, old.width, accuracy: 0.5, "Width changed", file: file, line: line)
        XCTAssertEqual(frame.height, old.height, accuracy: 0.5, "Height changed", file: file, line: line)
    }

    /// The element is on screen, can be tapped and lies fully inside the scroll view, so no scrolling is needed.
    @MainActor func assertVisible(_ element: XCUIElement, in app: XCUIApplication,
                                  file: StaticString = #filePath, line: UInt = #line)
    {
        XCTAssertTrue(element.exists, "\(element.identifier) missing", file: file, line: line)
        XCTAssertTrue(element.isHittable, "\(element.identifier) not hittable", file: file, line: line)
        let viewport = app.scrollViews.firstMatch.frame
        XCTAssertTrue(viewport.contains(element.frame), "\(element.identifier): \(element.frame) outside \(viewport)",
                      file: file, line: line)
    }

    /// Scrolls until the element can be tapped. It first waits for the element to have a real frame, because asking
    /// for hittability while a screen is still appearing fails with "Activation point invalid".
    @MainActor @discardableResult
    func reach(_ element: XCUIElement, in app: XCUIApplication,
               file: StaticString = #filePath, line: UInt = #line) -> XCUIElement
    {
        let settled = NSPredicate { object, _ in
            guard let element = object as? XCUIElement, element.exists else { return false }
            return !element.frame.isEmpty
        }
        expectation(for: settled, evaluatedWith: element)
        waitForExpectations(timeout: 15)
        for _ in 0 ..< 4 where !element.isHittable {
            app.swipeUp()
        }
        for _ in 0 ..< 8 where !element.isHittable {
            app.swipeDown()
        }
        XCTAssertTrue(element.isHittable, "\(element.identifier) not reachable", file: file, line: line)
        return element
    }

    /// Observe the actual viewport settling before inspecting rotated controls. Settling waits allow 15 s because
    /// parallel simulators answer accessibility queries slowly; they return as soon as the layout is stable.
    @MainActor func rotateAndWaitForLayout(_ orientation: UIDeviceOrientation, in app: XCUIApplication) {
        XCUIDevice.shared.orientation = orientation
        var previousFrame = CGRect.null
        let predicate = NSPredicate { object, _ in
            guard let element = object as? XCUIElement else { return false }
            let frame = element.frame
            defer { previousFrame = frame }
            let stable = abs(frame.minX - previousFrame.minX) < 0.01
                && abs(frame.minY - previousFrame.minY) < 0.01
                && abs(frame.width - previousFrame.width) < 0.01
                && abs(frame.height - previousFrame.height) < 0.01
            return stable && frame.minX > -0.01 && frame.minY > -0.01
                && orientation.isLandscape == (frame.width > frame.height)
        }
        expectation(for: predicate, evaluatedWith: app.scrollViews.firstMatch)
        waitForExpectations(timeout: 15)
    }
}
