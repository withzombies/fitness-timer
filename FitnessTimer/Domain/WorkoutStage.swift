import Foundation

nonisolated enum SessionStatus: Sendable {
    case ready
    case running
    case paused
    case completed
}

/// Which screen a workout shows. The phone and the external display both draw from it.
nonisolated enum WorkoutStage: Equatable, Sendable {
    case ready
    /// The 3-2-1 lead-in, with the seconds left.
    case preparing(count: Int)
    /// A running or paused workout after the lead-in.
    case active
    case completed

    /// The session keeps the status and the phase in step on ready and completed, so the snapshot is enough.
    init(snapshot: TimerSnapshot) {
        switch snapshot.phase {
        case .ready: self = .ready
        case .completed: self = .completed
        case .preparing: self = .preparing(count: snapshot.remainingSeconds ?? 0)
        case .work, .rest: self = .active
        }
    }
}

/// The background colour of a workout: Intervals fill the screen with the phase colour after the lead-in.
nonisolated enum PhaseTint: Equatable, Sendable {
    case neutral
    case work
    case rest

    init(mode: WorkoutMode, phase: TimerPhase) {
        switch (mode, phase) {
        case (.intervals, .work): self = .work
        case (.intervals, .rest): self = .rest
        default: self = .neutral
        }
    }
}

/// One row of the round list beside the EMOM and Intervals clocks, with the seconds it shows.
nonisolated enum RoundScheduleEntry: Equatable, Sendable {
    case finished
    /// The current round counts down its phase, work or rest.
    case current(Int)
    /// A later round shows its work time.
    case upcoming(Int)

    static func schedule(configuration: WorkoutConfiguration, snapshot: TimerSnapshot) -> [Self] {
        (1 ... configuration.rounds).map { round in
            if round < snapshot.round {
                return .finished
            }
            if round == snapshot.round {
                return .current(snapshot.remainingSeconds ?? 0)
            }
            return .upcoming(configuration.workSeconds)
        }
    }
}

/// The line under the mode name: the round, "Paused", or the AMRAP time so far, with a spoken form for VoiceOver.
/// Rest and Intervals clocks name the phase and the pause in large type, so this line never repeats them.
nonisolated struct RoundSubtitle: Sendable {
    let text: LocalizedStringResource
    let spoken: LocalizedStringResource

    /// Nil in Rest mode, where the clock's phase label is the only line the header needs.
    init?(configuration: WorkoutConfiguration, snapshot: TimerSnapshot, status: SessionStatus,
          locale: Locale = .autoupdatingCurrent)
    {
        switch configuration.mode {
        case .rest:
            return nil
        case .emom where status == .paused, .amrap where status == .paused:
            text = snapshot.phase.title(isPaused: true)
            spoken = text
        case .emom, .intervals:
            text = Self.roundLine(round: snapshot.round, of: configuration.rounds)
            spoken = text
        case .amrap:
            let elapsed = max(0, (configuration.totalSeconds ?? 0) - (snapshot.workoutRemainingSeconds ?? 0))
            text = LocalizedStringResource("\(ClockText.compact(seconds: elapsed, locale: locale)) elapsed",
                                           bundle: .catalog, comment: "AMRAP time since the start")
            spoken = LocalizedStringResource("\(ClockText.spoken(seconds: elapsed, locale: locale)) elapsed",
                                             bundle: .catalog, comment: "AMRAP time since the start")
        }
    }

    /// "Round 3 of 10", shared with the Live Activity.
    static func roundLine(round: Int, of rounds: Int) -> LocalizedStringResource {
        LocalizedStringResource("Round \(round) of \(rounds)", bundle: .catalog,
                                comment: "The current round and the number of rounds")
    }
}

/// The result line of a finished workout: "10:00 complete", or "7 rounds in 10:00" for AMRAP, with the time in
/// words for VoiceOver.
nonisolated struct CompletionLine: Sendable {
    let text: LocalizedStringResource
    let spoken: LocalizedStringResource

    init(configuration: WorkoutConfiguration, countedRounds: Int, locale: Locale = .autoupdatingCurrent) {
        let seconds = configuration.totalSeconds ?? 0
        let time = ClockText.compact(seconds: seconds, locale: locale)
        let words = ClockText.spoken(seconds: seconds, locale: locale)
        if configuration.mode == .amrap {
            let rounds = LocalizedStringResource.rounds(countedRounds)
            text = LocalizedStringResource("\(rounds) in \(time)", bundle: .catalog,
                                           comment: "AMRAP result: rounds, then the time cap")
            spoken = LocalizedStringResource("\(rounds) in \(words)", bundle: .catalog,
                                             comment: "AMRAP result: rounds, then the time cap")
        } else {
            text = LocalizedStringResource("\(time) complete", bundle: .catalog,
                                           comment: "Timed workout result: the total time")
            spoken = LocalizedStringResource("\(words) complete", bundle: .catalog,
                                             comment: "Timed workout result: the total time")
        }
    }
}

nonisolated extension LocalizedStringResource {
    /// "7 rounds", with the plural forms of each language.
    static func rounds(_ count: Int) -> Self {
        Self("\(count) rounds", bundle: .catalog, comment: "A number of workout rounds")
    }
}
