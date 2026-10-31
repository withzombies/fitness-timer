/// The haptic for each timer cue: a light tap counts down, a heavy tap marks a phase change,
/// and the system success pattern marks the end of the workout.
nonisolated enum HapticFeedback: Equatable, Sendable {
    case lightImpact
    case heavyImpact
    case success

    init(cue: TimerCue) {
        switch cue {
        case .countdown: self = .lightImpact
        case .transition: self = .heavyImpact
        case .completion: self = .success
        }
    }
}
