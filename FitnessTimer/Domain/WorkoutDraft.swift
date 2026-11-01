import Foundation

/// The setup being edited. Every value sits inside its field's limits, so a draft always starts.
nonisolated struct WorkoutDraft: Equatable, Sendable {
    let mode: WorkoutMode
    private var workSeconds: Int
    private var restSeconds: Int
    private var rounds: Int

    init(mode: WorkoutMode) {
        self.init(configuration: .defaults(for: mode))
    }

    /// Stored values decode inside the limits; clamping also covers configurations that callers build directly.
    init(configuration: WorkoutConfiguration) {
        mode = configuration.mode
        workSeconds = WorkoutField.work.clamped(configuration.workSeconds, for: mode)
        restSeconds = WorkoutField.rest.clamped(configuration.restSeconds, for: mode)
        rounds = WorkoutField.rounds.clamped(configuration.rounds, for: mode)
    }

    func configuration() throws(ConfigurationError) -> WorkoutConfiguration {
        try WorkoutConfiguration(mode: mode, workSeconds: workSeconds, restSeconds: restSeconds, rounds: rounds)
    }

    var fields: [WorkoutField] {
        mode.fields
    }

    func summary(locale: Locale = .autoupdatingCurrent) -> String {
        (try? configuration())?.summary(locale: locale) ?? "—"
    }

    func value(for field: WorkoutField) -> Int {
        switch field {
        case .work: workSeconds
        case .rest: restSeconds
        case .rounds: rounds
        }
    }

    mutating func set(_ value: Int, for field: WorkoutField) {
        let value = field.clamped(value, for: mode)
        switch field {
        case .work: workSeconds = value
        case .rest: restSeconds = value
        case .rounds: rounds = value
        }
    }

    mutating func adjust(_ field: WorkoutField, direction: Int) {
        set(field.stepped(value(for: field), direction: direction, for: mode), for: field)
    }
}

nonisolated extension WorkoutConfiguration {
    /// The symbolic summary in clock digits, such as "10 × 1:00" or "0:30 / 0:30".
    func summary(locale: Locale = .autoupdatingCurrent) -> String {
        let work = ClockText.compact(seconds: workSeconds, locale: locale)
        let rest = ClockText.compact(seconds: restSeconds, locale: locale)
        switch mode {
        case .emom: return "\(ClockText.count(rounds, locale: locale)) × \(work)"
        case .amrap: return work
        case .rest: return rest
        case .intervals: return "\(work) / \(rest)"
        }
    }

    /// The summary in words, for VoiceOver.
    var spokenSummary: LocalizedStringResource {
        let work = Duration.seconds(workSeconds)
        let rest = Duration.seconds(restSeconds)
        let rounds = LocalizedStringResource("\(rounds) rounds", bundle: .catalog,
                                             comment: "A number of workout rounds")
        switch mode {
        case .emom:
            return LocalizedStringResource("Every \(work, format: .spokenDuration) for \(rounds)", bundle: .catalog,
                                           comment: "EMOM summary for VoiceOver: interval length, then rounds")
        case .amrap:
            return LocalizedStringResource("Time cap of \(work, format: .spokenDuration)", bundle: .catalog,
                                           comment: "AMRAP summary for VoiceOver")
        case .rest:
            return LocalizedStringResource("\(rest, format: .spokenDuration) rest", bundle: .catalog,
                                           comment: "Rest mode summary for VoiceOver")
        case .intervals:
            return LocalizedStringResource(
                "\(rounds) of \(work, format: .spokenDuration) work and \(rest, format: .spokenDuration) rest",
                bundle: .catalog, comment: "Intervals summary for VoiceOver: rounds, work time, rest time")
        }
    }
}

nonisolated enum WorkoutField: String, Identifiable, Sendable {
    case work
    case rest
    case rounds

    var id: String {
        rawValue
    }

    func title(for mode: WorkoutMode) -> LocalizedStringResource {
        switch self {
        case .rounds: LocalizedStringResource("Rounds", bundle: .catalog, comment: "Setup field: number of rounds")
        case .rest: LocalizedStringResource("Rest", bundle: .catalog, comment: "Rest phase or rest duration")
        case .work:
            switch mode {
            case .emom:
                LocalizedStringResource("Every", bundle: .catalog, comment: "EMOM setup field: interval length")
            case .amrap:
                LocalizedStringResource("Time cap", bundle: .catalog, comment: "AMRAP setup field: total time")
            case .rest: LocalizedStringResource("Rest", bundle: .catalog, comment: "Rest phase or rest duration")
            case .intervals:
                LocalizedStringResource("Work", bundle: .catalog, comment: "Work phase or work duration")
            }
        }
    }

    func step(for mode: WorkoutMode) -> Int {
        if self == .rounds {
            return 1
        }
        if mode == .rest {
            return 15
        }
        if self == .rest || mode == .intervals {
            return 5
        }
        return mode == .amrap ? 60 : 15
    }

    /// The minute wheel of the duration editor.
    func minuteOptions(for mode: WorkoutMode) -> ClosedRange<Int> {
        let range = range(for: mode)
        return range.lowerBound / 60 ... range.upperBound / 60
    }

    /// The value inside this field's limits, to the second, so every editor produces a value that can start.
    func clamped(_ value: Int, for mode: WorkoutMode) -> Int {
        let range = range(for: mode)
        return min(range.upperBound, max(range.lowerBound, value))
    }

    /// The ± buttons move to the next step in their direction, so a value the wheels set between steps (0:23) goes
    /// to 0:25 or 0:20, never 0:28.
    func stepped(_ value: Int, direction: Int, for mode: WorkoutMode) -> Int {
        let step = step(for: mode)
        let below = value / step * step
        let next = direction > 0 ? below + step : (value == below ? below - step : below)
        return clamped(next, for: mode)
    }

    func range(for mode: WorkoutMode) -> ClosedRange<Int> {
        if self == .rounds {
            return 1 ... 99
        }
        if mode == .rest {
            return 15 ... 900
        }
        if self == .rest || mode == .intervals {
            return 5 ... 600
        }
        switch mode {
        case .emom: return 15 ... 600
        case .amrap: return 60 ... 3600
        case .rest: return 15 ... 900
        case .intervals: return 5 ... 600
        }
    }
}
