import Foundation

@MainActor
protocol TimerClock {
    var now: Duration { get }
    func waitForNextUpdate() async throws
}

@MainActor
struct ContinuousTimerClock: TimerClock {
    private let clock = ContinuousClock()
    private let origin = ContinuousClock.now

    var now: Duration {
        origin.duration(to: clock.now)
    }

    func waitForNextUpdate() async throws {
        try await clock.sleep(for: .milliseconds(50))
    }
}

@MainActor
protocol CuePlaying {
    func play(_ cue: TimerCue) throws
    func stop()
}

@MainActor
protocol ScreenAwakeControlling {
    func setKeepAwake(_ enabled: Bool)
}
