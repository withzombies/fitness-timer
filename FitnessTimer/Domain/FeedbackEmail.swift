import Foundation

/// The feedback address and a `mailto:` draft that carries the app and system versions, so a report says what it
/// ran on. Values are escaped by RFC 6068: spaces are `%20`, and `? = & # +` cannot end a value.
nonisolated enum FeedbackEmail {
    static let address = "ryan@aquilon.dev"

    private static let valueCharacters = CharacterSet.urlQueryAllowed.subtracting(CharacterSet(charactersIn: "?=&#+"))

    static func url(version: String, build: String, system: String) -> URL {
        let fields = [("subject", "FIT TMR Feedback"),
                      ("body", "\n\n—\nFIT TMR \(versionLine(version: version, build: build))\n\(system)")]
        let query = fields.map { name, value in
            "\(name)=\(value.addingPercentEncoding(withAllowedCharacters: valueCharacters) ?? "")"
        }
        return URL(string: "mailto:\(address)?\(query.joined(separator: "&"))")!
    }

    /// "1.2 (34)": the marketing version, then the build number.
    static func versionLine(version: String, build: String) -> String {
        "\(version) (\(build))"
    }
}
