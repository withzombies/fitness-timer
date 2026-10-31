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
}
