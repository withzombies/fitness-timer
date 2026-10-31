import SwiftUI

struct TimerDisplay: View {
    let snapshot: TimerSnapshot
    let configuration: WorkoutConfiguration
    let status: SessionStatus
    let width: CGFloat
    let height: CGFloat
    /// The largest clock size. A phone keeps 480; an external display lets the clock fill the screen.
    var maxClock: CGFloat = 480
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

    private var compact: Bool {
        height < 300
    }

    private var clockSize: CGFloat {
        let phase: CGFloat = isIntervals || configuration.mode == .rest ? (compact ? 35.0 : 55.0) : 0
        let prompt: CGFloat = readout.countdownPrompt == nil ? 0 : (compact ? 20.0 : 26.0)
        let progress: CGFloat = configuration.mode == .rest && snapshot.phase == .work ? 0 : (compact ? 6.0 : 10.0)
        let gaps: CGFloat = (phase > 0 ? 1 : 0) + (prompt > 0 ? 1 : 0) + (progress > 0 ? 1 : 0)
        let remaining = height - phase - prompt - progress - gaps * (compact ? 6 : 16)
        return min(maxClock, width * 0.58, max(24, remaining / 1.3))
    }

    var body: some View {
        VStack(spacing: compact ? 6 : 16) {
            if isIntervals || configuration.mode == .rest {
                Text(phaseTitle)
                    .textCase(.uppercase)
                    .font(TimerTheme.digits(compact ? 28 : 44, bold: true))
                    .tracking(4)
                    .accessibilityIdentifier("timer.phase")
                    .accessibilityValue(String(localized: phaseTitle))
            }
            if let prompt = readout.countdownPrompt {
                Text(prompt)
                    .font(TimerTheme.body(compact ? 14 : 18, strong: true))
                    .tracking(1)
                    .accessibilityIdentifier("timer.countdown")
            }
            Text(readout.time)
                .font(TimerTheme.digits(clockSize))
                .lineLimit(1)
                .minimumScaleFactor(0.3)
                .foregroundStyle(clockColor)
                .opacity(status == .paused ? 0.45 : 1)
                .accessibilityIdentifier("timer.remaining")
                .accessibilityLabel(timeLabel)
                .accessibilityValue(readout.spokenTime)
                .accessibilityAddTraits(.updatesFrequently)
            if !(configuration.mode == .rest && snapshot.phase == .work) {
                GeometryReader { geometry in
                    Capsule().fill(ink.opacity(isIntervals ? 0.2 : 0.12))
                    Capsule()
                        .fill(isIntervals ? ink : configuration.mode == .rest ? TimerTheme.blue : TimerTheme.orange)
                        .frame(width: max(0, geometry.size.width * snapshot.progress))
                }
                .frame(height: compact ? 6 : 10)
                .accessibilityElement()
                .accessibilityLabel("Interval progress")
                .accessibilityValue(snapshot.progress.formatted(.percent.precision(.fractionLength(0))))
            }
        }
        .frame(height: dynamicTypeSize.isAccessibilitySize ? nil : height)
        .foregroundStyle(ink)
    }
}
