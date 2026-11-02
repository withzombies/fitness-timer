import SwiftUI

@main
@MainActor
struct FitnessTimerApp: App {
    @State private var session: TimerSession
    @State private var library: WorkoutLibrary
    @State private var accessPrompt: BackgroundAccessPrompt
    /// The phase of all the app's scenes together. Only this drives the session, so a second scene, such as the
    /// external display, cannot pause the timer while the phone is still in use.
    @Environment(\.scenePhase) private var scenePhase

    init() {
        let arguments = ProcessInfo.processInfo.arguments
        let store = makeWorkoutStore(arguments: arguments)
        let cues = makeCuePlayer(arguments: arguments)
        _session = State(initialValue: TimerSession(
            clock: makeTimerClock(arguments: arguments),
            cues: cues,
            haptics: HapticFeedbackPlayer(
                isAvailable: HapticFeedbackPlayer.hardwareSupportsHaptics(arguments: arguments)),
            screen: ScreenAwakeController(), store: store, activity: LiveActivityController(),
            background: WorkoutKeepAlive(cues: cues)))
        _library = State(initialValue: WorkoutLibrary(store: store))
        _accessPrompt = State(initialValue: BackgroundAccessPrompt(access: makeBackgroundAccess(arguments: arguments)))
    }

    var body: some Scene {
        WindowGroup {
            TimerRootView(session: session, library: library, accessPrompt: accessPrompt)
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            session.setForeground(phase == .active)
        }
    }
}
