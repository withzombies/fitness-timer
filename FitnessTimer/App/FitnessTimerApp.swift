import SwiftUI

@main
@MainActor
struct FitnessTimerApp: App {
    @State private var session = TimerSession(
        clock: ContinuousTimerClock(), cues: AudioCuePlayer(), screen: ScreenAwakeController())

    var body: some Scene {
        WindowGroup {
            TimerRootView(session: session)
        }
    }
}
