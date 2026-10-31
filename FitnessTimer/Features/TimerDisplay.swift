import SwiftUI

struct TimerDisplay: View {
    let snapshot: TimerSnapshot
    let configuration: WorkoutConfiguration
    let status: SessionStatus
    let width: CGFloat
    let height: CGFloat
    /// The largest clock size. A phone keeps 480; an external display lets the clock fill the screen.
    var maxClock: CGFloat = 480
    /// Scales the phase label, prompt, progress bar and gaps. A phone keeps 1; a TV grows them with its height.
    var textScale: CGFloat = 1
    /// Scales the countdown prompt. Nil follows `textScale`; a TV makes the prompt as large as its round line.
    var promptScale: CGFloat?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isIntervals: Bool {
        configuration.mode == .intervals
    }

    private var ink: Color {
        isIntervals ? TimerTheme.background : TimerTheme.chalk
    }

    private var phaseTitle: LocalizedStringResource {
        status == .paused ? "Paused" : snapshot.phase.title
    }

    private var readout: TimerReadout {
        TimerReadout(snapshot: snapshot, configuration: configuration, status: status)
    }

    private var clockColor: Color {
        if isIntervals {
            return TimerTheme.background
        }
        if snapshot.countdown != nil, status == .running {
            return TimerTheme.orange
        }
        return configuration.mode == .rest ? TimerTheme.blue : TimerTheme.chalk
    }

    private var timeLabel: Text {
        configuration.mode == .rest && snapshot.phase == .work ? Text("Work elapsed") : Text("Time remaining")
    }

    private var showsPhase: Bool {
        isIntervals || configuration.mode == .rest
    }

    private var showsProgress: Bool {
        !(configuration.mode == .rest && snapshot.phase == .work)
    }

    private var metrics: TimerDisplayMetrics {
        TimerDisplayMetrics(width: width, height: height, hasPhase: showsPhase,
                            hasPrompt: readout.countdownPrompt != nil, hasProgress: showsProgress,
                            maxClock: maxClock, textScale: textScale, promptScale: promptScale)
    }

    var body: some View {
        let metrics = metrics
        return VStack(spacing: metrics.spacing) {
            if showsPhase {
                Text(phaseTitle)
                    .textCase(.uppercase)
                    .font(TimerTheme.digits(metrics.phaseFont, bold: true))
                    .tracking(4 * textScale)
                    .accessibilityIdentifier("timer.phase")
                    .accessibilityValue(String(localized: phaseTitle))
            }
            if let prompt = readout.countdownPrompt {
                Text(prompt)
                    .font(TimerTheme.body(metrics.promptFont, strong: true))
                    .tracking(promptScale ?? textScale)
                    .accessibilityIdentifier("timer.countdown")
            }
            Text(readout.time)
                .font(TimerTheme.digits(metrics.clockSize))
                .lineLimit(1)
                .minimumScaleFactor(0.3)
                .foregroundStyle(clockColor)
                .opacity(status == .paused ? 0.45 : 1)
                .accessibilityIdentifier("timer.remaining")
                .accessibilityLabel(timeLabel)
                .accessibilityValue(readout.spokenTime)
                .accessibilityAddTraits(.updatesFrequently)
            if showsProgress {
                GeometryReader { geometry in
                    Capsule().fill(ink.opacity(isIntervals ? 0.2 : 0.12))
                    Capsule()
                        .fill(isIntervals ? ink : configuration.mode == .rest ? TimerTheme.blue : TimerTheme.orange)
                        .frame(width: max(0, geometry.size.width * snapshot.progress))
                }
                .frame(height: metrics.progressHeight)
                .accessibilityElement()
                .accessibilityLabel("Interval progress")
                .accessibilityValue(snapshot.progress.formatted(.percent.precision(.fractionLength(0))))
            }
        }
        .frame(height: dynamicTypeSize.isAccessibilitySize ? nil : height)
        .foregroundStyle(ink)
    }
}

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
