import SwiftUI

@main
@MainActor
struct FitnessTimerApp: App {
    @State private var session = TimerSession(
        clock: FrozenTimerClock.fromArguments(ProcessInfo.processInfo.arguments) ?? ContinuousTimerClock(),
        cues: AudioCuePlayer(),
        haptics: HapticFeedbackPlayer(
            isAvailable: HapticFeedbackPlayer.hardwareSupportsHaptics(arguments: ProcessInfo.processInfo.arguments)),
        screen: ScreenAwakeController())

    var body: some Scene {
        WindowGroup {
            TimerRootView(session: session)
        }
    }
}
