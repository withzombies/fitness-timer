@testable import FitnessTimer
import Foundation
import Testing

struct FeedbackEmailTests {
    @Test func addressesTheOwnerWithAnEncodedSubjectAndDiagnostics() {
        let url = FeedbackEmail.url(version: "1.2", build: "34", system: "iOS 27.1")
        #expect(url.absoluteString == "mailto:ryan@aquilon.dev?subject=FIT%20TMR%20Feedback"
            + "&body=%0A%0A%E2%80%94%0AFIT%20TMR%201.2%20(34)%0AiOS%2027.1")
    }

    /// RFC 6068: spaces are %20 (not +), and ? = & # inside a value are escaped so they cannot end it.
    @Test func escapesReservedCharactersInsideValues() {
        let url = FeedbackEmail.url(version: "1 & 2", build: "a=b?#", system: "x+y")
        let query = url.absoluteString.split(separator: "?", maxSplits: 1).last.map(String.init) ?? ""
        #expect(query.contains("1%20%26%202"))
        #expect(query.contains("a%3Db%3F%23"))
        #expect(query.contains("x%2By"))
        #expect(!query.contains("+"))
        #expect(query.components(separatedBy: "&").count == 2)
    }

    @Test func versionLineCombinesVersionAndBuild() {
        #expect(FeedbackEmail.versionLine(version: "1.2", build: "34") == "1.2 (34)")
    }
}
