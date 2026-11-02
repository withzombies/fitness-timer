import CoreHaptics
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
        let options = LaunchOptions(arguments: ProcessInfo.processInfo.arguments)
        let store = makeWorkoutStore(options)
        let cues = AudioCuePlayer(isMuted: options.mutesCueAudio)
        // Simulators report no haptic hardware; UI tests assume it to show the control.
        let hasHaptics = options.assumesHapticHardware || CHHapticEngine.capabilitiesForHardware().supportsHaptics
        let access: any BackgroundAccess = options.skipsBackgroundAccessPrompt
            ? NoBackgroundAccess() : HealthWorkoutAccess()
        _session = State(initialValue: TimerSession(
            clock: makeTimerClock(options), cues: cues, haptics: HapticFeedbackPlayer(isAvailable: hasHaptics),
            screen: ScreenAwakeController(), store: store, activity: LiveActivityController(),
            background: WorkoutKeepAlive(cues: cues)))
        _library = State(initialValue: WorkoutLibrary(store: store))
        _accessPrompt = State(initialValue: BackgroundAccessPrompt(access: access))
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
