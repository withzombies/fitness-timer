import Foundation

/// What a Live Activity needs from a session, without wall-clock dates. The session measures `elapsed` on its
/// monotonic clock; the Live Activity adapter turns it into dates at the moment it updates the card.
nonisolated struct WorkoutProgress: Equatable, Sendable {
    let configuration: WorkoutConfiguration
    let restStartedAt: Duration?
    let elapsed: Duration
    let isPaused: Bool
}

/// The content of the workout Live Activity. The system draws the moving digits from these dates, so the card
/// keeps counting while the app is suspended; only the words wait for the app.
nonisolated struct WorkoutActivityState: Codable, Hashable, Sendable {
    let mode: WorkoutMode
    let phase: TimerPhase
    let round: Int
    let totalRounds: Int
    /// When the lead-in began, with pauses removed.
    let workoutStart: Date
    let phaseStart: Date
    /// Nil when the phase has no end: Rest mode work counts up until the athlete starts the recovery.
    let phaseEnd: Date?
    /// Nil in Rest mode, which has no workout total, and after completion.
    let workoutEnd: Date?
    /// Set while paused; the system clocks show the time left at this moment.
    let pausedAt: Date?
    /// The current phase is the last one, so its end is the end of the workout.
    let endsWorkout: Bool

    init(progress: WorkoutProgress, now: Date) {
        let configuration = progress.configuration
        let snapshot = TimerEngine(configuration: configuration, restStartedAt: progress.restStartedAt)
            .snapshot(at: progress.elapsed)
        mode = configuration.mode
        phase = snapshot.phase
        round = snapshot.round
        totalRounds = snapshot.totalRounds
        workoutStart = now.adding(.zero - progress.elapsed)
        phaseStart = now.adding(.zero - snapshot.phaseElapsed)
        pausedAt = progress.isPaused ? now : nil
        let phaseRemaining = Self.length(of: snapshot.phase, in: configuration).map { $0 - snapshot.phaseElapsed }
        let workoutRemaining = snapshot.phase == .completed ? nil : configuration.totalSeconds
            .map { .seconds(3 + $0) - progress.elapsed }
        phaseEnd = phaseRemaining.map { now.adding($0) }
        workoutEnd = workoutRemaining.map { now.adding($0) }
        endsWorkout = phaseRemaining != nil && phaseRemaining == workoutRemaining
    }

    /// The card is out of date at the next boundary unless the app updates it first. A paused card never is.
    var staleDate: Date? {
        pausedAt == nil ? phaseEnd : nil
    }

    /// The phase colour, as in the app: only Intervals tint work and rest.
    var tint: PhaseTint {
        PhaseTint(mode: mode, status: pausedAt == nil ? .running : .paused, phase: phase)
    }

    private static func length(of phase: TimerPhase, in configuration: WorkoutConfiguration) -> Duration? {
        switch phase {
        case .preparing: .seconds(3)
        case .work: configuration.mode == .rest ? nil : .seconds(configuration.workSeconds)
        case .rest: .seconds(configuration.restSeconds)
        case .ready, .completed: nil
        }
    }
}

private nonisolated extension Date {
    func adding(_ duration: Duration) -> Date {
        addingTimeInterval(duration / .seconds(1))
    }
}
