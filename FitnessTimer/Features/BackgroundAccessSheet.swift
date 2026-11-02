import SwiftUI

/// Shown once at launch while Health access is undecided: why FIT TMR needs it, then the system prompt.
struct BackgroundAccessSheet: View {
    let prompt: BackgroundAccessPrompt
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "lock.iphone")
                    .font(.system(size: 48, weight: .semibold))
                    .foregroundStyle(TimerTheme.orange)
                    .accessibilityHidden(true)
                Text("Keep the timer running when locked",
                     comment: "Launch sheet title before the Health permission prompt")
                    .font(TimerTheme.digits(34, bold: true))
                Text("""
                FIT TMR runs a workout session so the timer, its cues and the Lock Screen keep going while your \
                iPhone is locked. It never saves a workout to Health.
                """, comment: "Launch sheet text: why FIT TMR asks for Health access, and that it saves nothing")
                    .font(TimerTheme.body(17))
                    .foregroundStyle(TimerTheme.secondary)
                Button {
                    Task { await prompt.continue() }
                } label: {
                    Text("Continue", comment: "Launch sheet button that opens the Health permission prompt")
                }
                .buttonStyle(WorkoutButtonStyle(fill: TimerTheme.orange))
                .accessibilityIdentifier("access.continue")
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
