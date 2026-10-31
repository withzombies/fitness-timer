import AVFAudio
import SwiftUI

struct TimerRootView: View {
    @Bindable var session: TimerSession
    let library: WorkoutLibrary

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
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { _ in
            session.stopAudio()
        }
    }
}

