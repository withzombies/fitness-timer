import Foundation

nonisolated struct TimerReadout: Sendable {
    /// The clock digits: "m:ss", or the bare second during a 3-2-1 countdown.
    let time: String
    /// The same time in words, for VoiceOver.
    let spokenTime: String
    let countdownPrompt: LocalizedStringResource?

    init(snapshot: TimerSnapshot, configuration: WorkoutConfiguration, status: SessionStatus,
         locale: Locale = .autoupdatingCurrent)
    {
        if configuration.mode == .rest, snapshot.phase == .work {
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

    private static let nextRound = LocalizedStringResource("Next round in", bundle: .catalog,
                                                           comment: "Shown above a 3-2-1 countdown")
    private static let finishing = LocalizedStringResource("Finishing in", bundle: .catalog,
                                                           comment: "Shown above a 3-2-1 countdown")
    private static let workStarts = LocalizedStringResource("Work starts in", bundle: .catalog,
                                                            comment: "Shown above a 3-2-1 countdown")
    private static let restStarts = LocalizedStringResource("Rest starts in", bundle: .catalog,
                                                            comment: "Shown above a 3-2-1 countdown")
}
