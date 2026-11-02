import Foundation

nonisolated enum WorkoutMode: String, CaseIterable, Codable, Identifiable, Sendable {
    case emom
    case amrap
    case rest
    case intervals

    var id: String {
        rawValue
    }

    /// The mode name. The catalog marks the acronyms EMOM and AMRAP as not translatable.
    var title: LocalizedStringResource {
        switch self {
        case .emom: LocalizedStringResource("EMOM", bundle: .catalog, comment: "Mode acronym; do not translate")
        case .amrap: LocalizedStringResource("AMRAP", bundle: .catalog, comment: "Mode acronym; do not translate")
        case .rest: LocalizedStringResource("REST", bundle: .catalog, comment: "Mode name, upper case")
        case .intervals: LocalizedStringResource("INTERVALS", bundle: .catalog, comment: "Mode name, upper case")
        }
    }

    var subtitle: LocalizedStringResource {
        switch self {
        case .emom: LocalizedStringResource("Start a set on every interval", bundle: .catalog)
        case .amrap: LocalizedStringResource("As many rounds as possible", bundle: .catalog)
        case .rest: LocalizedStringResource("Work with a set recovery time", bundle: .catalog)
        case .intervals: LocalizedStringResource("Alternate work and recovery", bundle: .catalog)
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

    /// The setup fields this mode uses, in display order.
    var fields: [WorkoutField] {
        switch self {
        case .emom: [.work, .rounds]
        case .amrap: [.work]
        case .rest: [.rest]
        case .intervals: [.work, .rest, .rounds]
        }
    }
}

/// Why a configuration cannot exist. The editors cannot produce one, so these reject only bad stored data and
/// callers that build a configuration directly.
nonisolated enum ConfigurationError: Error, Sendable {
    case invalidDuration
    case invalidRounds
    case durationOverflow
    case outOfRange(WorkoutField, WorkoutMode)
}

nonisolated struct WorkoutConfiguration: Equatable, Sendable {
    let mode: WorkoutMode
    let workSeconds: Int
    let restSeconds: Int
    let rounds: Int
    let totalSeconds: Int?

    init(mode: WorkoutMode, workSeconds: Int, restSeconds: Int = 0, rounds: Int = 1) throws(ConfigurationError) {
        guard
            mode == .rest || workSeconds > 0, restSeconds >= 0,
            mode != .rest || restSeconds > 0, mode != .intervals || restSeconds > 0
        else {
            throw ConfigurationError.invalidDuration
        }
        guard rounds > 0 else { throw ConfigurationError.invalidRounds }
        let effectiveWork = WorkoutField.work.used(workSeconds, for: mode)
        let effectiveRest = WorkoutField.rest.used(restSeconds, for: mode)
        let effectiveRounds = WorkoutField.rounds.used(rounds, for: mode)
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
        self.init(inRangeMode: mode, work: workSeconds, rest: restSeconds, rounds: rounds)
    }

    /// A configuration from values inside every field's limits, such as a draft's, so it cannot fail.
    init(inRangeMode mode: WorkoutMode, work: Int, rest: Int, rounds: Int) {
        self.mode = mode
        workSeconds = WorkoutField.work.used(work, for: mode)
        restSeconds = WorkoutField.rest.used(rest, for: mode)
        self.rounds = WorkoutField.rounds.used(rounds, for: mode)
        totalSeconds = mode == .rest ? nil : workSeconds * self.rounds + restSeconds * (self.rounds - 1)
    }

    static func defaults(for mode: WorkoutMode) -> Self {
        switch mode {
        case .emom: Self(inRangeMode: mode, work: 60, rest: 0, rounds: 10)
        case .amrap: Self(inRangeMode: mode, work: 600, rest: 0, rounds: 1)
        case .rest: Self(inRangeMode: mode, work: 0, rest: 90, rounds: 1)
        case .intervals: Self(inRangeMode: mode, work: 30, rest: 30, rounds: 5)
        }
    }
}

/// Stored configurations decode through the same checks as the setup screen, so stored data can never
/// produce a workout that the steppers and the throwing initializer would reject.
private nonisolated extension WorkoutField {
    /// The value the mode uses; a mode ignores the fields it does not show.
    func used(_ value: Int, for mode: WorkoutMode) -> Int {
        switch self {
        case .work: mode == .rest ? 0 : value
        case .rest: mode == .intervals || mode == .rest ? value : 0
        case .rounds: mode.hasRounds ? value : 1
        }
    }
}

nonisolated extension WorkoutConfiguration: Codable {
    private enum CodingKeys: String, CodingKey {
        case mode, workSeconds, restSeconds, rounds
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let mode = try container.decode(WorkoutMode.self, forKey: .mode)
        let work = try container.decode(Int.self, forKey: .workSeconds)
        let rest = try container.decode(Int.self, forKey: .restSeconds)
        let rounds = try container.decode(Int.self, forKey: .rounds)
        let values: [WorkoutField: Int] = [.work: work, .rest: rest, .rounds: rounds]
        for field in mode.fields where !field.range(for: mode).contains(values[field] ?? 0) {
            throw ConfigurationError.outOfRange(field, mode)
        }
        try self.init(mode: mode, workSeconds: work, restSeconds: rest, rounds: rounds)
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(mode, forKey: .mode)
        try container.encode(workSeconds, forKey: .workSeconds)
        try container.encode(restSeconds, forKey: .restSeconds)
        try container.encode(rounds, forKey: .rounds)
    }
}
