import Foundation

nonisolated struct TimerReadout: Sendable {
    /// The clock digits: "m:ss", or the bare second during the lead-in and a 3-2-1 countdown.
    let time: String
    /// The same time in words, for VoiceOver.
    let spokenTime: String
    let countdownPrompt: LocalizedStringResource?
    /// What the clock measures, for VoiceOver.
    let timeLabel: LocalizedStringResource
    /// False during the lead-in and open work, which have no bar to fill.
    let showsProgress: Bool

    init(snapshot: TimerSnapshot, configuration: WorkoutConfiguration, status: SessionStatus,
         locale: Locale = .autoupdatingCurrent)
    {
        let isOpenWork = configuration.mode.isOpenWork(snapshot.phase)
        timeLabel = isOpenWork ? Self.workElapsed : Self.timeRemaining
        showsProgress = snapshot.phase != .preparing && !isOpenWork
        if snapshot.phase == .preparing {
            let seconds = snapshot.remainingSeconds ?? 0
            time = ClockText.count(seconds, locale: locale)
            spokenTime = ClockText.spoken(seconds: seconds, locale: locale)
            countdownPrompt = nil
            return
        }
        if isOpenWork {
            let elapsed = Int(snapshot.phaseElapsed.components.seconds)
            time = ClockText.compact(seconds: elapsed, locale: locale)
            spokenTime = ClockText.spoken(seconds: elapsed, locale: locale)
            countdownPrompt = nil
            return
        }
        guard
            status == .running, let seconds = snapshot.countdown,
            snapshot.phase == .work || snapshot.phase == .rest
        else {
            time = ClockText.compact(seconds: snapshot.remainingSeconds ?? 0, locale: locale)
            spokenTime = ClockText.spoken(seconds: snapshot.remainingSeconds ?? 0, locale: locale)
            countdownPrompt = nil
            return
        }
        time = ClockText.count(seconds, locale: locale)
        spokenTime = ClockText.spoken(seconds: seconds, locale: locale)
        let isLastRound = snapshot.round >= configuration.rounds
        switch configuration.mode {
        case .emom:
            countdownPrompt = isLastRound ? Self.finishing : Self.nextRound
        case .intervals:
            if snapshot.phase == .rest {
                countdownPrompt = Self.workStarts
            } else {
                countdownPrompt = isLastRound ? Self.finishing : Self.restStarts
            }
        case .rest:
            countdownPrompt = Self.workStarts
        case .amrap:
            countdownPrompt = Self.finishing
        }
    }

    static let workElapsed = LocalizedStringResource("Work elapsed", bundle: .catalog)
    static let timeRemaining = LocalizedStringResource("Time remaining", bundle: .catalog)
    static let nextRound = LocalizedStringResource("Next round in", bundle: .catalog,
                                                   comment: "Shown above a 3-2-1 countdown")
    static let finishing = LocalizedStringResource("Finishing in", bundle: .catalog,
                                                   comment: "Shown above a 3-2-1 countdown")
    static let workStarts = LocalizedStringResource("Work starts in", bundle: .catalog,
                                                    comment: "Shown above a 3-2-1 countdown")
    static let restStarts = LocalizedStringResource("Rest starts in", bundle: .catalog,
                                                    comment: "Shown above a 3-2-1 countdown")
}
