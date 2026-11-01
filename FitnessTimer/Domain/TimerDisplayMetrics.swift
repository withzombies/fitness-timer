import Foundation

/// The sizes inside `TimerDisplay`. The phase label, prompt and progress bar take their height first; the clock gets
/// what is left. `textScale` and `promptScale` grow the labels for a TV, where phone-sized labels are unreadable
/// across a room.
nonisolated struct TimerDisplayMetrics: Equatable, Sendable {
    let phaseFont: CGFloat
    let promptFont: CGFloat
    let progressHeight: CGFloat
    let spacing: CGFloat
    let clockSize: CGFloat

    init(width: CGFloat, height: CGFloat, hasPhase: Bool, hasPrompt: Bool, hasProgress: Bool, maxClock: CGFloat,
         textScale: CGFloat = 1, promptScale: CGFloat? = nil)
    {
        let compact = height / textScale < 300
        let promptScale = promptScale ?? textScale
        phaseFont = (compact ? 28 : 44) * textScale
        promptFont = (compact ? 14 : 18) * promptScale
        progressHeight = (compact ? 6 : 10) * textScale
        spacing = (compact ? 6 : 16) * textScale
        let phase = hasPhase ? (compact ? 35 : 55) * textScale : 0
        let prompt = hasPrompt ? (compact ? 20 : 26) * promptScale : 0
        let progress = hasProgress ? progressHeight : 0
        let gaps = CGFloat([hasPhase, hasPrompt, hasProgress].filter(\.self).count)
        let remaining = height - phase - prompt - progress - gaps * spacing
        clockSize = min(maxClock, width * 0.58, max(24, remaining / 1.3))
    }
}
