import Foundation

/// Which screen a workout shows. The phone and the external display both draw from it.
nonisolated enum WorkoutStage: Equatable, Sendable {
    case ready
    /// The 3-2-1 lead-in, with the seconds left.
    case preparing(count: Int)
    /// A running or paused workout after the lead-in.
    case active
    case completed

    init(status: SessionStatus, snapshot: TimerSnapshot) {
        switch status {
        case .ready: self = .ready
        case .completed: self = .completed
        case .running, .paused:
            self = snapshot.phase == .preparing ? .preparing(count: snapshot.remainingSeconds ?? 0) : .active
        }
    }
}

/// The background colour of a workout: Intervals fill the screen with the phase colour after the lead-in.
nonisolated enum PhaseTint: Equatable, Sendable {
    case neutral
    case work
    case rest

    init(mode: WorkoutMode, status: SessionStatus, phase: TimerPhase) {
        guard mode == .intervals, status == .running || status == .paused, phase != .preparing else {
            self = .neutral
            return
        }
        self = phase == .rest ? .rest : .work
    }
}

/// The line under the mode name: the round, the phase, or the AMRAP time so far, with a spoken form for VoiceOver.
nonisolated struct RoundSubtitle: Sendable {
    let text: LocalizedStringResource
    let spoken: LocalizedStringResource

    init(configuration: WorkoutConfiguration, snapshot: TimerSnapshot, status: SessionStatus,
         locale: Locale = .autoupdatingCurrent)
    {
        let phase: LocalizedStringResource = status == .paused
            ? LocalizedStringResource("Paused", bundle: .catalog, comment: "The workout is paused")
            : snapshot.phase.title
        switch configuration.mode {
        case _ where status == .paused, .rest:
            text = phase
            spoken = phase
        case .emom, .intervals:
            text = LocalizedStringResource("Round \(snapshot.round) of \(configuration.rounds)", bundle: .catalog,
                                           comment: "The current round and the number of rounds")
            spoken = text
        case .amrap:
            let elapsed = max(0, (configuration.totalSeconds ?? 0) - (snapshot.workoutRemainingSeconds ?? 0))
            text = LocalizedStringResource("\(ClockText.compact(seconds: elapsed, locale: locale)) elapsed",
                                           bundle: .catalog, comment: "AMRAP time since the start")
            spoken = LocalizedStringResource("\(ClockText.spoken(seconds: elapsed, locale: locale)) elapsed",
                                             bundle: .catalog, comment: "AMRAP time since the start")
        }
    }
}
