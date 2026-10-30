import Foundation

enum TimerPhase: String, Sendable {
    case ready
    case preparing
    case work
    case rest
    case completed

    var title: String {
        switch self {
        case .ready: "Ready"
        case .preparing: "Get ready"
        case .work: "Work"
        case .rest: "Rest"
        case .completed: "Complete"
        }
    }
}

enum TimerCue: Equatable, Sendable {
    case countdown(Int)
    case transition
    case completion
}

struct TimerSnapshot: Equatable, Sendable {
    let phase: TimerPhase
    let remainingSeconds: Int
    let round: Int
    let totalRounds: Int
    let workoutRemainingSeconds: Int
    let progress: Double
    let phaseIndex: Int
    let phaseElapsed: Duration

    var countdown: Int? {
        guard phase != .ready, phase != .completed, remainingSeconds <= 3 else { return nil }
        return remainingSeconds
    }

    static func ready(configuration: WorkoutConfiguration) -> Self {
        Self(
            phase: .ready, remainingSeconds: configuration.workSeconds,
            round: 1, totalRounds: configuration.rounds,
            workoutRemainingSeconds: configuration.totalSeconds, progress: 0,
            phaseIndex: -1, phaseElapsed: .zero)
    }
}

struct TimerEngine: Sendable {
    let configuration: WorkoutConfiguration

    func snapshot(at elapsed: Duration) -> TimerSnapshot {
        let elapsed = max(.zero, elapsed)
        if elapsed < .seconds(3) {
            return TimerSnapshot(
                phase: .preparing, remainingSeconds: 3 - Int(elapsed.components.seconds),
                round: 1, totalRounds: configuration.rounds,
                workoutRemainingSeconds: configuration.totalSeconds,
                progress: seconds(elapsed) / 3, phaseIndex: -1, phaseElapsed: elapsed)
        }
        let active = elapsed - .seconds(3)
        if active >= .seconds(configuration.totalSeconds) {
            return TimerSnapshot(
                phase: .completed, remainingSeconds: 0,
                round: configuration.rounds, totalRounds: configuration.rounds,
                workoutRemainingSeconds: 0, progress: 1,
                phaseIndex: Int.max, phaseElapsed: .zero)
        }
        return activeSnapshot(at: active)
    }

    func cue(from previous: Duration?, to elapsed: Duration) -> TimerCue? {
        let current = snapshot(at: elapsed)
        let previousSnapshot = previous.map { snapshot(at: $0) }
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
            workoutRemainingSeconds: configuration.totalSeconds - wholeSeconds,
            progress: min(1, seconds(phaseElapsed) / Double(length)),
            phaseIndex: index, phaseElapsed: phaseElapsed)
    }

    private func seconds(_ duration: Duration) -> Double {
        Double(duration.components.seconds) + Double(duration.components.attoseconds) / 1e18
    }
}
