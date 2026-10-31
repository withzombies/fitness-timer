import Foundation

nonisolated struct WorkoutDraft: Equatable, Sendable {
    let mode: WorkoutMode
    var workSecondsText: String
    var restSecondsText: String
    var roundsText: String

    init(mode: WorkoutMode) {
        self.init(configuration: .defaults(for: mode))
    }

    init(configuration: WorkoutConfiguration) {
        mode = configuration.mode
        workSecondsText = String(configuration.workSeconds)
        restSecondsText = String(configuration.restSeconds)
        roundsText = String(configuration.rounds)
    }

    func configuration() throws(ConfigurationError) -> WorkoutConfiguration {
        let work = mode == .rest ? 0 : try value(for: .work)
        let rest = mode == .intervals || mode == .rest ? try value(for: .rest) : 0
        let rounds = mode.hasRounds ? try value(for: .rounds) : 1
        return try WorkoutConfiguration(mode: mode, workSeconds: work, restSeconds: rest, rounds: rounds)
    }

    var fields: [WorkoutField] {
        mode.fields
    }

    func summary(locale: Locale = .autoupdatingCurrent) -> String {
        (try? configuration())?.summary(locale: locale) ?? "—"
    }

    func text(for field: WorkoutField) -> String {
        switch field {
        case .work: workSecondsText
        case .rest: restSecondsText
        case .rounds: roundsText
        }
    }

    mutating func setText(_ text: String, for field: WorkoutField) {
        switch field {
        case .work: workSecondsText = text
        case .rest: restSecondsText = text
        case .rounds: roundsText = text
        }
    }

    mutating func adjust(_ field: WorkoutField, direction: Int) {
        let range = field.range(for: mode)
        let current = Int(text(for: field)) ?? range.lowerBound
        let clamped = min(range.upperBound, max(range.lowerBound, current))
        let next = clamped + (direction > 0 ? field.step(for: mode) : -field.step(for: mode))
        setText(String(min(range.upperBound, max(range.lowerBound, next))), for: field)
    }

    private func value(for field: WorkoutField) throws(ConfigurationError) -> Int {
        guard let number = Int(text(for: field)) else {
            throw field == .rounds ? .invalidRounds : .invalidDuration
        }
        guard field.range(for: mode).contains(number) else {
            throw .outOfRange(field, mode)
        }
        return number
    }

    var validationMessage: LocalizedStringResource? {
        do {
            _ = try configuration()
            return nil
        } catch {
            return error.message
        }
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

    var inputIdentifier: String {
        switch self {
        case .work: "setup.workSeconds"
        case .rest: "setup.restSeconds"
        case .rounds: "setup.rounds"
        }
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
