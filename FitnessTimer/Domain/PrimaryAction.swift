/// The one control that Apple Watch Double Tap presses on the running screen: the most common action there, as the
/// Human Interface Guidelines ask. Every control still works by touch; Double Tap is only a shortcut.
nonisolated enum PrimaryAction: Sendable {
    case togglePause
    case addRound
    case startRest

    /// Nil before the start and after the end, when the running screen is not shown, and on the controls page: it is
    /// a list, where Double Tap scrolls instead.
    static func resolve(status: SessionStatus, mode: WorkoutMode, phase: TimerPhase,
                        isControlsPage: Bool) -> PrimaryAction?
    {
        switch status {
        case .ready, .completed: return nil
        case _ where isControlsPage: return nil
        case .paused: return .togglePause
        case .running:
            guard phase != .preparing else { return .togglePause }
            if mode == .amrap {
                return .addRound
            }
            return mode == .rest && phase == .work ? .startRest : .togglePause
        }
    }
}
