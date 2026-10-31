import SwiftUI

@main
@MainActor
struct FitnessTimerApp: App {
    @State private var session: TimerSession
    @State private var library: WorkoutLibrary

    init() {
        let arguments = ProcessInfo.processInfo.arguments
        let store = makeWorkoutStore(arguments: arguments)
        _session = State(initialValue: TimerSession(
            clock: FrozenTimerClock.fromArguments(arguments) ?? ContinuousTimerClock(),
            cues: AudioCuePlayer(),
            haptics: HapticFeedbackPlayer(
                isAvailable: HapticFeedbackPlayer.hardwareSupportsHaptics(arguments: arguments)),
            screen: ScreenAwakeController(), store: store))
        _library = State(initialValue: WorkoutLibrary(store: store))
    }

    var body: some Scene {
        WindowGroup {
            TimerRootView(session: session, library: library)
        }
    }
}
