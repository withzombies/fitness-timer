import Foundation

nonisolated struct WorkoutDraft: Sendable {
    let mode: WorkoutMode
    var workSecondsText: String
    var restSecondsText: String
    var roundsText: String

    init(mode: WorkoutMode) {
        let defaults = WorkoutConfiguration.defaults(for: mode)
        self.mode = mode
        workSecondsText = String(defaults.workSeconds)
        restSecondsText = String(defaults.restSeconds)
        roundsText = String(defaults.rounds)
    }

    func configuration() throws -> WorkoutConfiguration {
        let work = mode == .rest ? 0 : try value(for: .work)
        let rest = mode == .intervals || mode == .rest ? try value(for: .rest) : 0
        let rounds = mode.hasRounds ? try value(for: .rounds) : 1
        return try WorkoutConfiguration(mode: mode, workSeconds: work, restSeconds: rest, rounds: rounds)
    }

    var fields: [WorkoutField] {
        switch mode {
        case .emom: [.work, .rounds]
        case .amrap: [.work]
        case .rest: [.rest]
        case .intervals: [.work, .rest, .rounds]
        }
    }

    var summary: String {
        (try? configuration())?.summary ?? "—"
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

    private func value(for field: WorkoutField) throws -> Int {
        guard let number = Int(text(for: field)) else {
            throw field == .rounds ? ConfigurationError.invalidRounds : ConfigurationError.invalidDuration
        }
        let range = field.range(for: mode)
        guard range.contains(number) else {
            throw ConfigurationError.outOfRange(label: field.title(for: mode), lower: range.lowerBound,
                                                upper: range.upperBound)
        }
        return number
    }

    var validationMessage: String? {
        do {
            _ = try configuration()
            return nil
        } catch {
            return error.localizedDescription
        }
    }
}

nonisolated extension WorkoutConfiguration {
    var summary: String {
        let work = ClockText.compact(seconds: workSeconds)
        switch mode {
        case .emom: return "\(rounds) × \(work)"
        case .amrap: return work
        case .rest: return ClockText.compact(seconds: restSeconds)
        case .intervals: return "\(work) / \(ClockText.compact(seconds: restSeconds))"
        }
    }
}

nonisolated enum ClockText {
    static func compact(seconds: Int) -> String {
        let formatted = format(seconds: seconds)
        return formatted.hasPrefix("0") ? String(formatted.dropFirst()) : formatted
    }

    static func format(seconds: Int) -> String {
        let seconds = max(0, seconds)
        let minutes = (seconds / 60) % 60
        let remainder = padded(seconds % 60)
        if seconds >= 3600 {
            return "\(seconds / 3600):\(padded(minutes)):\(remainder)"
        }
        return "\(padded(minutes)):\(remainder)"
    }

    private static func padded(_ value: Int) -> String {
        value < 10 ? "0\(value)" : String(value)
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

    func title(for mode: WorkoutMode) -> String {
        switch self {
        case .rounds: "Rounds"
        case .rest: "Rest"
        case .work:
            switch mode {
            case .emom: "Every"
            case .amrap: "Time cap"
            case .rest: "Rest"
            case .intervals: "Work"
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
