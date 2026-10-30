import AVFAudio
import SwiftUI

struct TimerRootView: View {
    @Bindable var session: TimerSession
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedMode: WorkoutMode

    init(session: TimerSession, initialMode: WorkoutMode = .emom) {
        self.session = session
        _selectedMode = State(initialValue: initialMode)
    }

    var body: some View {
        NavigationStack {
            WorkoutView(mode: selectedMode, session: session) { mode in
                guard !session.isLocked else { return }
                session.reset()
                selectedMode = mode
            }
            .id(selectedMode)
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .onChange(of: scenePhase, initial: true) { _, phase in
            session.setForeground(phase == .active)
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { _ in
            session.stopAudio()
        }
    }
}
