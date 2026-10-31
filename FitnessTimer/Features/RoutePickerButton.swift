import AVKit
import SwiftUI

extension EnvironmentValues {
    /// True while `ExternalTimerView` is on a connected display or an AirPlay screen-mirroring target.
    @Entry var isShowingOnExternalDisplay = false
}

/// The cue buttons and the AirPlay picker, which share the timer header on iPhone and iPad.
struct HeaderButtons: View {
    @Bindable var session: TimerSession
    var ink = TimerTheme.chalk
    var filled = false

    var body: some View {
        HStack(spacing: 10) {
            CueButtons(session: session, ink: ink, filled: filled)
            RoutePickerButton(ink: ink, filled: filled)
        }
    }
}

/// The system AirPlay picker in the style of the cue buttons. Choosing a speaker or TV moves the cue sounds there;
/// the picture follows only through Screen Mirroring, which `ScreenMirroringHint` explains.
struct RoutePickerButton: View {
    var ink = TimerTheme.chalk
    var filled = false

    var body: some View {
        RoutePicker(ink: UIColor(ink))
            .frame(width: 56, height: 56)
            .background(filled ? TimerTheme.surface : .clear, in: RoundedRectangle(cornerRadius: 16))
            .overlay {
                if !filled {
                    RoundedRectangle(cornerRadius: 16).strokeBorder(ink.opacity(0.3), lineWidth: 2)
                }
            }
    }
}

private struct RoutePicker: UIViewRepresentable {
    let ink: UIColor

    func makeUIView(context _: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView()
        // List Apple TV and AirPlay TVs before speakers: the point is the biggest screen in the room.
        picker.prioritizesVideoDevices = true
        picker.accessibilityIdentifier = "airplay.picker"
        picker.accessibilityLabel = String(localized: "Show on TV", comment: "AirPlay button: choose a TV or speaker")
        picker.accessibilityHint = String(localized: "Choose an Apple TV or AirPlay speaker",
                                          comment: "AirPlay button hint")
        return picker
    }

    func updateUIView(_ picker: AVRoutePickerView, context _: Context) {
        picker.tintColor = ink
        picker.activeTintColor = UIColor(TimerTheme.orange)
    }
}

/// Explains how to put the timer on a TV. An app cannot start Screen Mirroring itself, and the timer view appears on
/// the TV only through Screen Mirroring or a cable (iOS 27+).
struct ScreenMirroringHint: View {
    @Environment(\.isShowingOnExternalDisplay) private var isShowing

    var body: some View {
        if #available(iOS 27, *), !isShowing {
            Text("To show the timer on a TV, open Control Center and choose Screen Mirroring.")
                .font(TimerTheme.body(13))
                .foregroundStyle(TimerTheme.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("airplay.hint")
        }
    }
}
