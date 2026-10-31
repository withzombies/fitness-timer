import XCTest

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

    /// Observe the actual viewport settling before inspecting rotated controls.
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
        }
        expectation(for: predicate, evaluatedWith: app.scrollViews.firstMatch)
        waitForExpectations(timeout: 5)
    }
}
