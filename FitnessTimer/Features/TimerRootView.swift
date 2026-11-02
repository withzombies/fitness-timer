import AVFAudio
import SwiftUI

struct TimerRootView: View {
    @Bindable var session: TimerSession
    let library: WorkoutLibrary
    @Bindable var accessPrompt: BackgroundAccessPrompt

    private var selectedMode: WorkoutMode {
        library.selectedMode ?? .emom
    }

    var body: some View {
        NavigationStack {
            WorkoutView(mode: selectedMode, session: session, library: library) { mode in
                guard !session.isLocked else { return }
                session.reset()
                library.select(mode)
            }
            .id(selectedMode)
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .modifier(ExternalDisplayAccessory(session: session))
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { _ in
            session.stopAudio()
        }
        .sheet(isPresented: $accessPrompt.isPresented) {
            BackgroundAccessSheet(prompt: accessPrompt)
        }
    }
}

/// Shows `ExternalTimerView` on a connected display or an AirPlay screen-mirroring target (iOS 27+). The system
/// adds the display as a non-interactive scene; the phone keeps its own screen and controls.
private struct ExternalDisplayAccessory: ViewModifier {
    let session: TimerSession

    func body(content: Content) -> some View {
        if #available(iOS 27, *) {
            content
                .sceneAccessory {
                    ExternalNonInteractiveAccessory {
                        ExternalTimerView(session: session)
                    }
                }
        } else {
            content
        }
    }
}
