import Foundation
import SwiftUI

/// The platform opens these public pages in its URL handler; the timer has no embedded web view.
struct AppInformationView: View {
    private static let support = URL(string: "https://www.aquilon.dev/fittmr/")!
    private static let privacy = URL(string: "https://www.aquilon.dev/fittmr/privacy/")!
    private static let terms = URL(string: "https://www.aquilon.dev/fittmr/terms/")!

    var body: some View {
        List {
            Link("Support", destination: Self.support)
                .accessibilityIdentifier("help.support")
                .accessibilityValue(Self.support.absoluteString)
            Link("Privacy Policy", destination: Self.privacy)
                .accessibilityIdentifier("help.privacy")
                .accessibilityValue(Self.privacy.absoluteString)
            Link("Terms of Use", destination: Self.terms)
                .accessibilityIdentifier("help.terms")
                .accessibilityValue(Self.terms.absoluteString)
        }
        .navigationTitle("Help and Privacy")
        .navigationBarTitleDisplayMode(.inline)
    }
}
