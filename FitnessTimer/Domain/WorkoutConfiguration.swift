import Foundation

nonisolated enum WorkoutMode: String, CaseIterable, Identifiable, Sendable {
    case emom
    case amrap
    case rest
    case intervals

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .emom: "EMOM"
        case .amrap: "AMRAP"
        case .rest: "REST"
        case .intervals: "INTERVALS"
        }
    }

    var subtitle: String {
        switch self {
        case .emom: "Start a set on every interval"
        case .amrap: "As many rounds as possible"
        case .rest: "Work with a set recovery time"
        case .intervals: "Alternate work and recovery"
        }
    }

    var symbol: String {
        switch self {
        case .emom: "arrow.trianglehead.2.clockwise.rotate.90"
        case .amrap: "flame"
        case .rest: "pause.circle"
        case .intervals: "repeat"
        }
    }

    var hasRounds: Bool {
        self == .emom || self == .intervals
    }
}

nonisolated enum ConfigurationError: LocalizedError, Sendable {
    case invalidDuration
    case invalidRounds
    case durationOverflow
    case outOfRange(label: String, lower: Int, upper: Int)

    var errorDescription: String? {
        switch self {
        case .invalidDuration: "Enter a positive number of seconds for each interval."
        case .invalidRounds: "Enter at least one round."
        case .durationOverflow: "This workout is too long. Reduce its duration or rounds."
        case let .outOfRange(label, lower, upper): "\(label) must be between \(lower) and \(upper)."
        }
    }
}

nonisolated struct WorkoutConfiguration: Equatable, Sendable {
    let mode: WorkoutMode
    let workSeconds: Int
    let restSeconds: Int
    let rounds: Int
    let totalSeconds: Int?

    init(mode: WorkoutMode, workSeconds: Int, restSeconds: Int = 0, rounds: Int = 1) throws {
        guard
            mode == .rest || workSeconds > 0, restSeconds >= 0,
            mode != .rest || restSeconds > 0, mode != .intervals || restSeconds > 0
        else {
            throw ConfigurationError.invalidDuration
        }
        guard rounds > 0 else { throw ConfigurationError.invalidRounds }
        let effectiveRounds = mode.hasRounds ? rounds : 1
        let effectiveRest = mode == .intervals || mode == .rest ? restSeconds : 0
        let effectiveWork = mode == .rest ? 0 : workSeconds
        let work = effectiveWork.multipliedReportingOverflow(by: effectiveRounds)
        let rest = effectiveRest.multipliedReportingOverflow(by: effectiveRounds - 1)
        let total = work.partialValue.addingReportingOverflow(rest.partialValue)
        let cycle = effectiveWork.addingReportingOverflow(effectiveRest)
        guard
            !work.overflow, !rest.overflow, !total.overflow, !cycle.overflow,
            total.partialValue <= Int.max - 3
        else {
            throw ConfigurationError.durationOverflow
        }
        self.mode = mode
        self.workSeconds = effectiveWork
        self.restSeconds = effectiveRest
        self.rounds = effectiveRounds
        totalSeconds = mode == .rest ? nil : total.partialValue
    }

    private init(mode: WorkoutMode, work: Int, rest: Int, rounds: Int, total: Int?) {
        self.mode = mode
        workSeconds = work
        restSeconds = rest
        self.rounds = rounds
        totalSeconds = total
    }

    static func defaults(for mode: WorkoutMode) -> Self {
        switch mode {
        case .emom: Self(mode: mode, work: 60, rest: 0, rounds: 10, total: 600)
        case .amrap: Self(mode: mode, work: 600, rest: 0, rounds: 1, total: 600)
        case .rest: Self(mode: mode, work: 0, rest: 90, rounds: 1, total: nil)
        case .intervals: Self(mode: mode, work: 30, rest: 30, rounds: 5, total: 270)
        }
    }
}
