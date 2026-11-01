import SwiftUI

enum TimerTheme {
    static let background = Color(rgb: 0x0B0B0C)
    static let surface = Color(rgb: 0x18181A)
    static let raised = Color(rgb: 0x26262A)
    static let outline = Color(rgb: 0x3A3A3F)
    static let chalk = Color(rgb: 0xF4F2EE)
    static let secondary = Color(rgb: 0xA3A09A)
    static let orange = Color(rgb: 0xFF6B1A)
    static let blue = Color(rgb: 0x4DA3FF)

    /// The screen colour for a phase tint, and the ink that reads on it.
    static func background(_ tint: PhaseTint) -> Color {
        switch tint {
        case .neutral: background
        case .work: orange
        case .rest: blue
        }
    }

    static func ink(_ tint: PhaseTint) -> Color {
        tint == .neutral ? chalk : background
    }

    static func body(_ size: CGFloat = 17, strong: Bool = false) -> Font {
        .custom(strong ? "Barlow-SemiBold" : "Barlow-Regular", size: size, relativeTo: .body)
    }

    static func digits(_ size: CGFloat, bold: Bool = false) -> Font {
        .custom(bold ? "BarlowCondensed-Bold" : "BarlowCondensed-SemiBold", size: size, relativeTo: .largeTitle)
            .monospacedDigit()
    }
}

private extension Color {
    init(rgb: UInt32) {
        self.init(red: Double((rgb >> 16) & 255) / 255,
                  green: Double((rgb >> 8) & 255) / 255, blue: Double(rgb & 255) / 255)
    }
}

struct WorkoutButtonStyle: ButtonStyle {
    var fill = TimerTheme.chalk
    var ink = TimerTheme.background
    var outlined = false
    var compact = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(TimerTheme.digits(compact ? 24 : 30, bold: true))
            // A long word ("Отменить") shrinks to fit rather than breaking across lines.
            .lineLimit(1)
            .allowsTightening(true)
            .minimumScaleFactor(0.5)
            .padding(.horizontal, 20)
            .padding(.vertical, compact ? 10 : 18)
            .frame(maxWidth: .infinity, minHeight: compact ? 52 : 72)
            .foregroundStyle(ink)
            .background(outlined ? .clear : fill, in: RoundedRectangle(cornerRadius: 24))
            .overlay {
                if outlined {
                    RoundedRectangle(cornerRadius: 24).strokeBorder(ink.opacity(0.4), lineWidth: 2)
                }
            }
            .opacity(!isEnabled ? 0.35 : configuration.isPressed ? 0.75 : 1)
    }
}

/// Sound and haptics buttons. Haptics is hidden on hardware that cannot play haptics.
struct CueButtons: View {
    @Bindable var session: TimerSession
    var ink = TimerTheme.chalk

    var body: some View {
        HStack(spacing: 10) {
            if session.supportsHaptics {
                cueButton(systemImage: session.isHapticsEnabled ? "iphone.radiowaves.left.and.right" : "iphone.slash") {
                    session.isHapticsEnabled.toggle()
                }
                .accessibilityLabel("Haptics")
                .accessibilityValue(session.isHapticsEnabled ? Text("On") : Text("Off"))
                .accessibilityIdentifier("haptics.toggle")
            }
            cueButton(systemImage: session.isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill") {
                session.isSoundEnabled.toggle()
            }
            .accessibilityLabel(session.isSoundEnabled ? Text("Mute sound") : Text("Enable sound"))
            .accessibilityIdentifier("sound.toggle")
        }
    }

    private func cueButton(systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.title3)
                .fixedButtonIcon()
                .frame(width: 56, height: 56)
                .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(ink.opacity(0.3), lineWidth: 2) }
        }
        .buttonStyle(.plain)
        .foregroundStyle(ink)
        .accessibilityShowsLargeContentViewer()
    }
}

extension View {
    /// An icon in a fixed-size button stops growing at the largest standard text size, as system bar icons do, so it
    /// stays inside the button. Pair the button with `accessibilityShowsLargeContentViewer()` for a large preview.
    func fixedButtonIcon() -> some View {
        dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
