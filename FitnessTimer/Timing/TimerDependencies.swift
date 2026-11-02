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

/// The workout's Live Activity. `show` starts or updates it, `finish` ends it with a short summary after the
/// workout completes, and `remove` takes it away at once after a reset.
@MainActor
protocol WorkoutActivityControlling {
    func show(_ progress: WorkoutProgress)
    func finish(_ progress: WorkoutProgress)
    func remove()
}

/// What the system's background-run card shows: the mode, the round (in EMOM and Intervals, after the lead-in), the
/// phase and the share of the workout done.
nonisolated struct BackgroundRunStatus: Equatable, Sendable {
    let mode: WorkoutMode
    let phase: TimerPhase
    let round: Int?
    let totalRounds: Int
    let fraction: Double
}

/// Experiment: lets a timed workout keep running while the app is away (iOS continued processing). The system can
/// refuse or end the run at any time; `onEnd` reports that, and `isRunning` says whether the app may work now.
@MainActor
protocol BackgroundRunning {
    var isRunning: Bool { get }
    func begin(_ status: BackgroundRunStatus, onEnd: @escaping @MainActor () -> Void)
    func update(_ status: BackgroundRunStatus)
    func end()
}

/// The watch and previews never run in the background.
struct NoBackgroundRunning: BackgroundRunning {
    var isRunning: Bool {
        false
    }

    func begin(_: BackgroundRunStatus, onEnd _: @escaping @MainActor () -> Void) {}
    func update(_: BackgroundRunStatus) {}
    func end() {}
}

/// The watch and previews have no Live Activity.
struct NoWorkoutActivity: WorkoutActivityControlling {
    func show(_: WorkoutProgress) {}
    func finish(_: WorkoutProgress) {}
    func remove() {}
}

/// The app's clock: a frozen moment for store screenshots, a faster clock for UI tests, otherwise real time.
@MainActor
func makeTimerClock(arguments: [String]) -> any TimerClock {
    if let frozen = FrozenTimerClock.fromArguments(arguments) {
        return frozen
    }
    if let scaled = ScaledTimerClock.fromArguments(arguments) {
        return scaled
    }
    return ContinuousTimerClock()
}

/// Runs a base clock several times faster, so UI tests do not wait out real lead-ins and phases. Only the
/// `-uiTestClockScale` launch argument selects it; a normal launch never does.
@MainActor
final class ScaledTimerClock: TimerClock {
    static let launchArgument = "-uiTestClockScale"
    static let scales = 2 ... 50

    let scale: Int
    private let base: any TimerClock

    init(base: any TimerClock = ContinuousTimerClock(), scale: Int) {
        self.base = base
        self.scale = scale
    }

    static func fromArguments(_ arguments: [String]) -> ScaledTimerClock? {
        guard
            let index = arguments.firstIndex(of: launchArgument),
            arguments.indices.contains(index + 1),
            let scale = Int(arguments[index + 1]), scales.contains(scale) else { return nil }
        return ScaledTimerClock(scale: scale)
    }

    var now: Duration {
        base.now * scale
    }

    func waitForNextUpdate() async throws {
        try await base.waitForNextUpdate()
    }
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
