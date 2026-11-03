import SwiftUI
import UIKit

/// Shown once at launch while Health access is undecided: why FIT TMR needs it, then the system prompt.
struct BackgroundAccessSheet: View {
    let prompt: BackgroundAccessPrompt

    /// The sheet shows on iPhone and iPad, so the icon shows the device the user holds.
    static func lockSymbol(for idiom: UIUserInterfaceIdiom) -> String {
        idiom == .pad ? "lock.ipad" : "lock.iphone"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: Self.lockSymbol(for: UIDevice.current.userInterfaceIdiom))
                    .font(.system(size: 48, weight: .semibold))
                    .foregroundStyle(TimerTheme.orange)
                    .accessibilityHidden(true)
                Text("Keep the timer running while locked",
                     comment: "Launch sheet title before the Health permission prompt")
                    .font(TimerTheme.digits(34, bold: true))
                Text("""
                FIT TMR runs a workout session so the timer and its cues keep going after you lock the screen, \
                and your workout shows on the Lock Screen. It never saves workouts to Health.
                """, comment: "Launch sheet text: why FIT TMR asks for Health access, and that it saves nothing")
                    .font(TimerTheme.body(17))
                    .foregroundStyle(TimerTheme.secondary)
                Button {
                    Task { await prompt.continue() }
                } label: {
                    Text("Continue", comment: "Launch sheet button that opens the Health permission prompt")
                }
                .buttonStyle(WorkoutButtonStyle.filled(TimerTheme.orange))
            }
            .multilineTextAlignment(.center)
            .padding(24)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .foregroundStyle(TimerTheme.chalk)
        .background(TimerTheme.background)
        .presentationBackground(TimerTheme.background)
        .interactiveDismissDisabled()
    }
}
