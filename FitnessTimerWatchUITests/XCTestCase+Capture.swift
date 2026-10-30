import XCTest

@MainActor
extension XCTestCase {
    /// Keeps a named screenshot in the result bundle for inspection or export.
    func capture(_ app: XCUIApplication, name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
