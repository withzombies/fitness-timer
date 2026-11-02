import Foundation

/// The sizes on the running screen. The header, round counter, round rail, muted label and buttons take their height
/// first; the clock gets what is left. A wide window moves the round schedule or the round counter into a side
/// column, except in rest mode, which has neither.
nonisolated struct RunningLayout: Equatable, Sendable {
    let isWide: Bool
    let compact: Bool
    let spacing: CGFloat
    let spacerLength: CGFloat
    let controlHeight: CGFloat
    /// The EMOM round rail's height, or nil when the screen shows no rail.
    let railHeight: CGFloat?
    let displayWidth: CGFloat
    let sideWidth: CGFloat
    let scheduleHeight: CGFloat
    let displayHeight: CGFloat

    /// Two columns need a landscape window of at least 540 points; accessibility text sizes keep one column.
    static func isWide(size: CGSize, isAccessibilitySize: Bool) -> Bool {
        size.width >= 540 && size.width > size.height && !isAccessibilitySize
    }

    init(size: CGSize, isWide: Bool, headerHeight: CGFloat, configuration: WorkoutConfiguration, phase: TimerPhase,
         isSoundEnabled: Bool)
    {
        let mode = configuration.mode
        let wide = isWide && mode != .rest
        let compact = size.height < 650
        let spacing: CGFloat = compact ? 8 : 16
        let controlHeight: CGFloat = compact ? 52 : 76
        let isOpenWork = mode.isOpenWork(phase)
        let controls = wide && mode != .amrap ? 0
            : controlHeight * (isOpenWork ? 2 : 1) + (isOpenWork ? 12 : 0)
        let rounds: CGFloat = !wide && mode == .amrap ? (compact ? 100 : 164) : 0
        let railHeight: CGFloat? = !wide && mode == .emom && configuration.rounds <= 20 ? (compact ? 12 : 28) : nil
        let rail = railHeight ?? 0
        let gaps: CGFloat = 4 + (rounds > 0 ? 1 : 0) + (rail > 0 ? 1 : 0) + (isSoundEnabled ? 0 : 1)
        let extras: CGFloat = isSoundEnabled ? 0 : 36
        let spacerLength: CGFloat = compact ? 0 : 12
        self.isWide = wide
        self.compact = compact
        self.spacing = spacing
        self.spacerLength = spacerLength
        self.controlHeight = controlHeight
        self.railHeight = railHeight
        displayWidth = wide ? size.width * 0.64 : size.width
        sideWidth = size.width * 0.32
        scheduleHeight = max(80, size.height - controlHeight - spacing)
        displayHeight = max(56, size.height - headerHeight - controls - rounds - rail
            - gaps * spacing - 2 * spacerLength - extras)
    }
}
