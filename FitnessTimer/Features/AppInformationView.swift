import Foundation
import SwiftUI
#if os(iOS)
import UIKit
#endif

/// About FIT TMR, feedback, the TV hint and the public pages. The platform opens the pages in its URL handler; the
/// timer has no embedded web view. The watch shows only the About text and the pages: watchOS opens no `mailto:`
/// links, and a watch cannot mirror its screen.
struct AppInformationView: View {
    private static let support = URL(string: "https://www.aquilon.dev/fittmr/")!
    private static let privacy = URL(string: "https://www.aquilon.dev/fittmr/privacy/")!
    private static let terms = URL(string: "https://www.aquilon.dev/fittmr/terms/")!

    private static let about = LocalizedStringResource(
        "help.about",
        defaultValue: """
        FIT TMR is a simple timer for EMOM, AMRAP, interval and rest workouts. Big numbers and clear cues let you \
        train without squinting. Your settings stay on this device: no account, no ads, no tracking.
        """,
        comment: "About FIT TMR: what the app is for. FIT TMR is the app name; keep it and the mode names as they are.")
    private static let television = LocalizedStringResource(
        "help.tv",
        defaultValue: """
        Open Control Center, tap Screen Mirroring and choose your Apple TV or AirPlay TV. The TV shows a large \
        timer while you control it from here.
        """,
        comment: "How to show the timer on a TV. Use Apple's own names for Control Center and Screen Mirroring.")

    @Environment(\.dismiss) private var dismiss

    private static let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    private static let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""

    var body: some View {
        List {
            Section {
                Text(Self.about)
                    .accessibilityIdentifier("help.about")
                Text("Version \(FeedbackEmail.versionLine(version: Self.version, build: Self.build))",
                     comment: "App version and build number, for example 1.2 (34)")
                    .foregroundStyle(TimerTheme.secondary)
                    .accessibilityIdentifier("help.version")
                #if os(iOS)
                feedback
                #endif
            } header: {
                Text("About FIT TMR", comment: "Section title. FIT TMR is the app name; do not translate it.")
            }
            .surfaceRows()
            #if os(iOS)
            if #available(iOS 27, *) {
                Section {
                    Text(Self.television)
                        .accessibilityIdentifier("help.tv")
                } header: {
                    Text("Show on a TV", comment: "Section title for showing the timer on a TV with AirPlay")
                }
                .surfaceRows()
            }
            #endif
            Section {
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
            .surfaceRows()
        }
        .navigationTitle("Help and Privacy")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .background(TimerTheme.background.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }.accessibilityIdentifier("help.done")
            }
        }
        .font(TimerTheme.body())
        .foregroundStyle(TimerTheme.chalk)
        .tint(TimerTheme.orange)
        #endif
    }

    #if os(iOS)
    /// Mail opens a draft that names the app and system versions. Without a mail account the link does nothing, so
    /// the address is shown too, with a Copy action.
    @ViewBuilder
    private var feedback: some View {
        let device = UIDevice.current
        Link("Send Feedback", destination: FeedbackEmail.url(version: Self.version, build: Self.build,
                                                             system: "\(device.systemName) \(device.systemVersion)"))
            .accessibilityIdentifier("help.feedback")
            .accessibilityValue(FeedbackEmail.address)
        Text(verbatim: FeedbackEmail.address)
            .foregroundStyle(TimerTheme.secondary)
            .contextMenu {
                Button("Copy Email Address", systemImage: "doc.on.doc") {
                    UIPasteboard.general.string = FeedbackEmail.address
                }
            }
            .accessibilityIdentifier("help.email")
    }
    #endif
}

private extension View {
    /// The phone's dark surface rows, as in Presets; the watch keeps its system rows.
    func surfaceRows() -> some View {
        #if os(iOS)
        listRowBackground(TimerTheme.surface)
        #else
        self
        #endif
    }
}
