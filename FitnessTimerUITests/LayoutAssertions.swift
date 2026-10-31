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
}
