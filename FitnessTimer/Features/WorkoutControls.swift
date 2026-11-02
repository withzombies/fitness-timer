import SwiftUI

struct WorkoutButtonStyle: ButtonStyle {
    /// The background colour; `nil` draws an outline in `ink` instead.
    private let fill: Color?
    private let ink: Color
    private let compact: Bool
    @Environment(\.isEnabled) private var isEnabled

    static func filled(_ fill: Color, ink: Color = TimerTheme.background, compact: Bool = false) -> Self {
        Self(fill: fill, ink: ink, compact: compact)
    }

    static func outlined(_ ink: Color, compact: Bool = false) -> Self {
        Self(fill: nil, ink: ink, compact: compact)
    }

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
            .background(fill ?? .clear, in: RoundedRectangle(cornerRadius: 24))
            .overlay {
                if fill == nil {
                    RoundedRectangle(cornerRadius: 24).strokeBorder(ink.opacity(0.4), lineWidth: 2)
                }
            }
            .opacity(!isEnabled ? 0.35 : configuration.isPressed ? 0.75 : 1)
    }
}

/// Sound and haptics buttons. Haptics is hidden on hardware that cannot play haptics.
struct CueButtons: View {
    let session: TimerSession
    var ink = TimerTheme.chalk

    var body: some View {
        HStack(spacing: 10) {
            if session.supportsHaptics {
                IconButton(systemImage: hapticsSymbol, ink: ink) { session.isHapticsEnabled.toggle() }
                    .accessibilityLabel("Haptics")
                    .accessibilityValue(session.isHapticsEnabled ? Text("On") : Text("Off"))
                    .accessibilityIdentifier("haptics.toggle")
            }
            IconButton(systemImage: soundSymbol, ink: ink) { session.isSoundEnabled.toggle() }
                .accessibilityLabel(session.isSoundEnabled ? Text("Mute sound") : Text("Enable sound"))
                .accessibilityIdentifier("sound.toggle")
        }
    }

    private var hapticsSymbol: String {
        session.isHapticsEnabled ? "iphone.radiowaves.left.and.right" : "iphone.slash"
    }

    private var soundSymbol: String {
        session.isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill"
    }
}

/// A square outlined button that shows one SF Symbol, used for the setup toolbar and the cue toggles.
struct IconButton: View {
    let systemImage: String
    var ink = TimerTheme.chalk
    let action: () -> Void

    var body: some View {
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
