import Foundation

nonisolated enum TimerPhase: String, Codable, Sendable {
    case ready
    case preparing
    case work
    case rest
    case completed

    var title: LocalizedStringResource {
        switch self {
        case .ready: LocalizedStringResource("Ready", bundle: .catalog, comment: "Timer phase before a workout")
        case .preparing:
            LocalizedStringResource("Get ready", bundle: .catalog, comment: "Timer phase: the lead-in before work")
        case .work: LocalizedStringResource("Work", bundle: .catalog, comment: "Work phase or work duration")
        case .rest: LocalizedStringResource("Rest", bundle: .catalog, comment: "Rest phase or rest duration")
        case .completed: LocalizedStringResource("Complete", bundle: .catalog, comment: "Timer phase: workout finished")
        }
    }

    /// "Paused" in place of the phase name while the session is paused.
    func title(isPaused: Bool) -> LocalizedStringResource {
        isPaused ? LocalizedStringResource("Paused", bundle: .catalog, comment: "The workout is paused") : title
    }

    /// The big word on the completion screen.
    static let finished = LocalizedStringResource("finish.title", defaultValue: "Done", bundle: .catalog,
                                                  comment: "Big word shown when the whole workout has finished")
}

nonisolated enum TimerCue: Equatable, Sendable {
    case countdown(Int)
    case transition
    case completion
}

nonisolated struct TimerSnapshot: Equatable, Sendable {
    let phase: TimerPhase
    let remainingSeconds: Int?
    let round: Int
    let totalRounds: Int
    let workoutRemainingSeconds: Int?
    let progress: Double
    let phaseIndex: Int
    let phaseElapsed: Duration
    /// Nil when the phase has no end: before the start, Rest mode work, and after completion.
    let phaseLength: Duration?

    var countdown: Int? {
        guard
            phase != .ready, phase != .completed, let remainingSeconds,
            (1 ... 3).contains(remainingSeconds) else { return nil }
        return remainingSeconds
    }

    static func ready(configuration: WorkoutConfiguration) -> Self {
        Self(
            phase: .ready, remainingSeconds: configuration.mode == .rest ? nil : configuration.workSeconds,
            round: 1, totalRounds: configuration.rounds,
            workoutRemainingSeconds: configuration.totalSeconds, progress: 0,
            phaseIndex: -1, phaseElapsed: .zero, phaseLength: nil)
    }
}

nonisolated struct TimerEngine: Equatable, Sendable {
    static let leadInSeconds = 3
    static let leadIn = Duration.seconds(leadInSeconds)

    let configuration: WorkoutConfiguration

    var restStartedAt: Duration?

    func snapshot(at elapsed: Duration) -> TimerSnapshot {
        let elapsed = max(.zero, elapsed)
        if elapsed < Self.leadIn {
            return TimerSnapshot(
                phase: .preparing, remainingSeconds: Self.leadInSeconds - Int(elapsed.components.seconds),
                round: 1, totalRounds: configuration.rounds,
                workoutRemainingSeconds: configuration.totalSeconds,
                progress: elapsed / Self.leadIn, phaseIndex: -1, phaseElapsed: elapsed, phaseLength: Self.leadIn)
        }
        if configuration.mode == .rest {
            return restSnapshot(at: elapsed)
        }
        let active = elapsed - Self.leadIn
        if active >= .seconds(configuration.totalSeconds ?? 0) {
            return TimerSnapshot(
                phase: .completed, remainingSeconds: 0,
                round: configuration.rounds, totalRounds: configuration.rounds,
                workoutRemainingSeconds: 0, progress: 1,
                phaseIndex: Int.max, phaseElapsed: .zero, phaseLength: nil)
        }
        return activeSnapshot(at: active)
    }

    func cue(from previousSnapshot: TimerSnapshot?, to current: TimerSnapshot) -> TimerCue? {
        if current.phase == .completed {
            return previousSnapshot?.phase == .completed ? nil : .completion
        }
        let changedPhase = previousSnapshot?.phaseIndex != current.phaseIndex
        if current.phase != .preparing, changedPhase, current.phaseElapsed < .seconds(1) {
            return .transition
        }
        guard let countdown = current.countdown else { return nil }
        let changedCountdown = previousSnapshot?.countdown != countdown
        return changedPhase || changedCountdown ? .countdown(countdown) : nil
    }

    private func restSnapshot(at elapsed: Duration) -> TimerSnapshot {
        let restEnd = restStartedAt.map { $0 + .seconds(configuration.restSeconds) }
        let isRest = restEnd.map { elapsed < $0 } ?? false
        let start = isRest ? (restStartedAt ?? Self.leadIn) : (restEnd ?? Self.leadIn)
        let phaseElapsed = elapsed - start
        let remaining = isRest ? configuration.restSeconds - Int(phaseElapsed.components.seconds) : nil
        return TimerSnapshot(
            phase: isRest ? .rest : .work, remainingSeconds: remaining,
            round: 1, totalRounds: 1, workoutRemainingSeconds: nil,
            progress: isRest ? phaseElapsed / .seconds(configuration.restSeconds) : 0,
            phaseIndex: isRest ? 1 : 0, phaseElapsed: phaseElapsed,
            phaseLength: isRest ? .seconds(configuration.restSeconds) : nil)
    }

    private func activeSnapshot(at active: Duration) -> TimerSnapshot {
        let wholeSeconds = Int(active.components.seconds)
        let cycle = configuration.workSeconds + configuration.restSeconds
        let roundIndex = wholeSeconds / cycle
        let isRest = wholeSeconds % cycle >= configuration.workSeconds
        let length = isRest ? configuration.restSeconds : configuration.workSeconds
        let phaseStart = roundIndex * cycle + (isRest ? configuration.workSeconds : 0)
        let phaseElapsed = active - .seconds(phaseStart)
        return TimerSnapshot(
            phase: isRest ? .rest : .work,
            remainingSeconds: length - Int(phaseElapsed.components.seconds),
            round: roundIndex + 1, totalRounds: configuration.rounds,
            workoutRemainingSeconds: (configuration.totalSeconds ?? 0) - wholeSeconds,
            progress: min(1, phaseElapsed / .seconds(length)),
            phaseIndex: roundIndex * 2 + (isRest ? 1 : 0), phaseElapsed: phaseElapsed,
            phaseLength: .seconds(length))
    }
}
