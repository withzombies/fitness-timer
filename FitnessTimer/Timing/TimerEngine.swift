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
            phaseIndex: -1, phaseElapsed: .zero)
    }
}

nonisolated struct TimerEngine: Sendable {
    let configuration: WorkoutConfiguration

    var restStartedAt: Duration?

    func snapshot(at elapsed: Duration) -> TimerSnapshot {
        let elapsed = max(.zero, elapsed)
        if elapsed < .seconds(3) {
            return TimerSnapshot(
                phase: .preparing, remainingSeconds: 3 - Int(elapsed.components.seconds),
                round: 1, totalRounds: configuration.rounds,
                workoutRemainingSeconds: configuration.totalSeconds,
                progress: seconds(elapsed) / 3, phaseIndex: -1, phaseElapsed: elapsed)
        }
        if configuration.mode == .rest {
            return restSnapshot(at: elapsed)
        }
        let active = elapsed - .seconds(3)
        if active >= .seconds(configuration.totalSeconds ?? 0) {
            return TimerSnapshot(
                phase: .completed, remainingSeconds: 0,
                round: configuration.rounds, totalRounds: configuration.rounds,
                workoutRemainingSeconds: 0, progress: 1,
                phaseIndex: Int.max, phaseElapsed: .zero)
        }
        return activeSnapshot(at: active)
    }

    func cue(from previous: Duration?, to elapsed: Duration) -> TimerCue? {
        cue(from: previous.map { snapshot(at: $0) }, to: snapshot(at: elapsed))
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
        let start = isRest ? (restStartedAt ?? .seconds(3)) : (restEnd ?? .seconds(3))
        let phaseElapsed = elapsed - start
        let remaining = isRest ? configuration.restSeconds - Int(phaseElapsed.components.seconds) : nil
        return TimerSnapshot(
            phase: isRest ? .rest : .work, remainingSeconds: remaining,
            round: 1, totalRounds: 1, workoutRemainingSeconds: nil,
            progress: isRest ? seconds(phaseElapsed) / Double(configuration.restSeconds) : 0,
            phaseIndex: isRest ? 1 : 0, phaseElapsed: phaseElapsed)
    }

    private func activeSnapshot(at active: Duration) -> TimerSnapshot {
        let wholeSeconds = Int(active.components.seconds)
        let cycle = configuration.workSeconds + configuration.restSeconds
        let roundIndex = configuration.mode.hasRounds ? wholeSeconds / cycle : 0
        let withinRound = configuration.mode.hasRounds ? wholeSeconds % cycle : wholeSeconds
        let isRest = configuration.mode == .rest || withinRound >= configuration.workSeconds
        let restOffset = configuration.mode == .intervals && isRest ? configuration.workSeconds : 0
        let length = restOffset > 0 ? configuration.restSeconds : configuration.workSeconds
        let phaseStart = roundIndex * cycle + restOffset
        let phaseElapsed = active - .seconds(phaseStart)
        let index = configuration.mode == .intervals ? roundIndex * 2 + (isRest ? 1 : 0) : roundIndex
        return TimerSnapshot(
            phase: isRest ? .rest : .work,
            remainingSeconds: length - Int(phaseElapsed.components.seconds),
            round: roundIndex + 1, totalRounds: configuration.rounds,
            workoutRemainingSeconds: (configuration.totalSeconds ?? 0) - wholeSeconds,
            progress: min(1, seconds(phaseElapsed) / Double(length)),
            phaseIndex: index, phaseElapsed: phaseElapsed)
    }

    private func seconds(_ duration: Duration) -> Double {
        Double(duration.components.seconds) + Double(duration.components.attoseconds) / 1e18
    }
}
