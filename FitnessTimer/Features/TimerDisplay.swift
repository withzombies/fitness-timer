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

    private var tint: PhaseTint {
        PhaseTint(mode: configuration.mode, phase: snapshot.phase)
    }

    /// Intervals after the lead-in: the screen is the phase colour, so the clock and bar take the ink.
    private var isTinted: Bool {
        tint != .neutral
    }

    private var ink: Color {
        TimerTheme.ink(tint)
    }

    private var phaseTitle: LocalizedStringResource {
        snapshot.phase.title(isPaused: status == .paused)
    }

    private var readout: TimerReadout {
        TimerReadout(snapshot: snapshot, configuration: configuration, status: status)
    }

    private var clockColor: Color {
        if isTinted {
            return ink
        }
        if snapshot.countdown != nil, status == .running {
            return TimerTheme.orange
        }
        return configuration.mode == .rest ? TimerTheme.blue : TimerTheme.chalk
    }

    private var showsPhase: Bool {
        isIntervals || configuration.mode == .rest
    }

    var body: some View {
        let readout = readout
        let metrics = TimerDisplayMetrics(width: width, height: height, hasPhase: showsPhase,
                                          hasPrompt: readout.countdownPrompt != nil,
                                          hasProgress: readout.showsProgress,
                                          maxClock: maxClock, textScale: textScale, promptScale: promptScale)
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
                .accessibilityLabel(Text(readout.timeLabel))
                .accessibilityValue(readout.spokenTime)
                .accessibilityAddTraits(.updatesFrequently)
            if readout.showsProgress {
                GeometryReader { geometry in
                    Capsule().fill(ink.opacity(isTinted ? 0.2 : 0.12))
                    Capsule()
                        .fill(isTinted ? ink : configuration.mode == .rest ? TimerTheme.blue : TimerTheme.orange)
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
