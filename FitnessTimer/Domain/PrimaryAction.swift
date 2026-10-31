/// The one control that Apple Watch Double Tap presses: the most common action on the current screen, as the
/// Human Interface Guidelines ask. Every control still works by touch; Double Tap is only a shortcut.
nonisolated enum PrimaryAction: Sendable {
    case start
    case pause
    case resume
    case addRound
    case startRest
    case reset

    /// Nil on the controls page: it is a list, where Double Tap scrolls instead.
    static func resolve(status: SessionStatus, mode: WorkoutMode, phase: TimerPhase,
                        isControlsPage: Bool) -> PrimaryAction?
    {
        switch status {
        case .ready: return .start
        case .completed: return .reset
        case _ where isControlsPage: return nil
        case .paused: return .resume
        case .running:
            guard phase != .preparing else { return .pause }
            if mode == .amrap {
                return .addRound
            }
            return mode == .rest && phase == .work ? .startRest : .pause
        }
    }
}
