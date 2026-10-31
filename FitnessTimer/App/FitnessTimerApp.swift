import SwiftUI

@main
@MainActor
struct FitnessTimerApp: App {
    @State private var session = TimerSession(
        clock: FrozenTimerClock.fromArguments(ProcessInfo.processInfo.arguments) ?? ContinuousTimerClock(),
        cues: AudioCuePlayer(), haptics: HapticFeedbackPlayer(), screen: ScreenAwakeController())

    var body: some Scene {
        WindowGroup {
            TimerRootView(session: session)
        }
    }
}
