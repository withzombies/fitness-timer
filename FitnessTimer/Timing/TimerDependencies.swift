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

/// Haptic hardware. `prepare()` wakes it shortly before a cue so the tap is on time.
@MainActor
protocol HapticPlaying {
    var isAvailable: Bool { get }
    func prepare()
    func play(_ feedback: HapticFeedback)
}

@MainActor
protocol ScreenAwakeControlling {
    func setKeepAwake(_ enabled: Bool)
}

/// Holds a running workout at one designed moment so App Store screenshots show exact digits.
/// `now` stays at zero until the first update tick, then jumps to `elapsed` and never moves again.
@MainActor
final class FrozenTimerClock: TimerClock {
    static let launchArgument = "-storeScreenshotElapsedSeconds"

    private let target: Duration
    private var ticked = false

    init(elapsed: Duration) {
        target = elapsed
    }

    static func fromArguments(_ arguments: [String]) -> FrozenTimerClock? {
        guard
            let index = arguments.firstIndex(of: launchArgument),
            arguments.indices.contains(index + 1),
            let seconds = Int(arguments[index + 1]), seconds >= 0 else { return nil }
        return FrozenTimerClock(elapsed: .seconds(seconds))
    }

    var now: Duration {
        ticked ? target : .zero
    }

    func waitForNextUpdate() async throws {
        try await ContinuousClock().sleep(for: .milliseconds(50))
        ticked = true
    }
}
