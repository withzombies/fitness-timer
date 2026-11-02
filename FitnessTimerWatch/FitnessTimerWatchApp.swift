import SwiftUI

@main
@MainActor
struct FitnessTimerWatchApp: App {
    @State private var session: TimerSession
    @State private var library: WorkoutLibrary

    init() {
        let arguments = ProcessInfo.processInfo.arguments
        let store = makeWorkoutStore(arguments: arguments)
        _session = State(initialValue: TimerSession(
            clock: makeTimerClock(arguments: arguments),
            cues: makeCuePlayer(arguments: arguments), haptics: WatchHapticPlayer(),
            screen: WatchScreenController(), store: store))
        _library = State(initialValue: WorkoutLibrary(store: store))
    }

    var body: some Scene {
        WindowGroup {
            WatchTimerRootView(session: session, library: library)
        }
    }
}
