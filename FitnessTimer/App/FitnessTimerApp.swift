import SwiftUI

@main
@MainActor
struct FitnessTimerApp: App {
    @State private var session: TimerSession
    @State private var library: WorkoutLibrary
    /// The phase of all the app's scenes together. Only this drives the session, so a second scene, such as the
    /// external display, cannot pause the timer while the phone is still in use.
    @Environment(\.scenePhase) private var scenePhase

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
        .onChange(of: scenePhase, initial: true) { _, phase in
            session.setForeground(phase == .active)
        }
    }
}
