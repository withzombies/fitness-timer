nonisolated struct TimerReadout: Sendable {
    let time: String
    let countdownPrompt: String?

    init(snapshot: TimerSnapshot, configuration: WorkoutConfiguration, status: SessionStatus) {
        if configuration.mode == .rest, snapshot.phase == .work {
            time = ClockText.compact(seconds: Int(snapshot.phaseElapsed.components.seconds))
            countdownPrompt = nil
            return
        }
        guard
            status == .running, let seconds = snapshot.countdown,
            snapshot.phase == .work || snapshot.phase == .rest
        else {
            time = ClockText.compact(seconds: snapshot.remainingSeconds ?? 0)
            countdownPrompt = nil
            return
        }
        time = String(seconds)
        switch configuration.mode {
        case .emom:
            countdownPrompt = snapshot.round < configuration.rounds ? "Next round in" : "Finishing in"
        case .intervals:
            if snapshot.phase == .rest {
                countdownPrompt = "Work starts in"
            } else {
                countdownPrompt = snapshot.round < configuration.rounds ? "Rest starts in" : "Finishing in"
            }
        case .rest:
            countdownPrompt = "Work starts in"
        case .amrap:
            countdownPrompt = "Finishing in"
        }
    }
}
