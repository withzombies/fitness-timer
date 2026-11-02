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
    func play(_ cue: TimerCue)
    func stop()
}

/// Keeps the audio session on between cues while a workout runs away from the screen, until `release()`.
@MainActor
protocol AudioHolding {
    func hold()
    func release()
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

/// Keeps a running workout going while the app is away, so the Live Activity and the cues follow each phase.
/// `isRunning` says whether the session should keep updating away from the screen.
@MainActor
protocol BackgroundRunning {
    var isRunning: Bool { get }
    func begin()
    func end()
}

/// The watch and previews never run in the background.
struct NoBackgroundRunning: BackgroundRunning {
    var isRunning: Bool {
        false
    }

    func begin() {}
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
func makeTimerClock(_ options: LaunchOptions) -> any TimerClock {
    if let elapsed = options.frozenElapsed {
        return FrozenTimerClock(elapsed: elapsed)
    }
    if let scale = options.clockScale {
        return ScaledTimerClock(scale: scale)
    }
    return ContinuousTimerClock()
}

/// Runs a base clock several times faster, so UI tests do not wait out real lead-ins and phases. Only
/// `LaunchOptions.clockScale` selects it; a normal launch never does.
@MainActor
final class ScaledTimerClock: TimerClock {
    let scale: Int
    private let base: any TimerClock

    init(base: any TimerClock = ContinuousTimerClock(), scale: Int) {
        self.base = base
        self.scale = scale
    }

    var now: Duration {
        base.now * scale
    }

    func waitForNextUpdate() async throws {
        try await base.waitForNextUpdate()
    }
}

/// Holds a running workout at one designed moment so App Store screenshots show exact digits.
/// `now` stays at zero until the first update tick of the base clock, then jumps to `elapsed` and never moves again.
@MainActor
final class FrozenTimerClock: TimerClock {
    private let target: Duration
    private let base: any TimerClock
    private var ticked = false

    init(elapsed: Duration, base: any TimerClock = ContinuousTimerClock()) {
        target = elapsed
        self.base = base
    }

    var now: Duration {
        ticked ? target : .zero
    }

    func waitForNextUpdate() async throws {
        try await base.waitForNextUpdate()
        ticked = true
    }
}
