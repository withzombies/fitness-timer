import SwiftUI

@main
@MainActor
struct FitnessTimerWatchApp: App {
    @State private var session: TimerSession
    @State private var library: WorkoutLibrary
    @Environment(\.scenePhase) private var scenePhase

    init() {
        let options = LaunchOptions(arguments: ProcessInfo.processInfo.arguments)
        let store = makeWorkoutStore(options)
        _session = State(initialValue: TimerSession(
            clock: makeTimerClock(options),
            cues: AudioCuePlayer(isMuted: options.mutesCueAudio), haptics: WatchHapticPlayer(),
            screen: WatchScreenController(), store: store))
        _library = State(initialValue: WorkoutLibrary(store: store))
    }

    var body: some Scene {
        WindowGroup {
            WatchTimerRootView(session: session, library: library)
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            session.setForeground(phase == .active)
        }
    }
}
