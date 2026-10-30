import SwiftUI

@main
@MainActor
struct FitnessTimerWatchApp: App {
    @State private var session = TimerSession(
        clock: FrozenTimerClock.fromArguments(ProcessInfo.processInfo.arguments) ?? ContinuousTimerClock(),
        cues: WatchCuePlayer(), screen: WatchScreenController())

    var body: some Scene {
        WindowGroup {
            WatchTimerRootView(session: session)
        }
    }
}
