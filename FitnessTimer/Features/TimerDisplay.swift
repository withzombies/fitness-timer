import SwiftUI

struct TimerDisplay: View {
    let snapshot: TimerSnapshot
    let configuration: WorkoutConfiguration
    let status: SessionStatus
    let width: CGFloat

    private var isIntervals: Bool {
        configuration.mode == .intervals
    }

    private var ink: Color {
        isIntervals ? TimerTheme.background : TimerTheme.chalk
    }

    private var phaseTitle: String {
        status == .paused ? "Paused" : snapshot.phase.title
    }

    private var elapsed: Int {
        max(0, configuration.totalSeconds - snapshot.workoutRemainingSeconds)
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

    var body: some View {
        VStack(spacing: 16) {
            if isIntervals {
                Text(phaseTitle.uppercased())
                    .font(TimerTheme.digits(44, bold: true))
                    .tracking(4)
                    .accessibilityIdentifier("timer.phase")
                    .accessibilityValue(phaseTitle)
            }
            if let prompt = readout.countdownPrompt {
                Text(prompt)
                    .font(TimerTheme.body(18, strong: true))
                    .tracking(1)
                    .accessibilityIdentifier("timer.countdown")
            }
            Text(readout.time)
                .font(TimerTheme.digits(min(480, width * 0.58)))
                .lineLimit(1)
                .minimumScaleFactor(0.3)
                .foregroundStyle(clockColor)
                .opacity(status == .paused ? 0.45 : 1)
                .accessibilityIdentifier("timer.remaining")
                .accessibilityLabel("Time remaining")
                .accessibilityValue(readout.time)
                .accessibilityAddTraits(.updatesFrequently)
            GeometryReader { geometry in
                Capsule().fill(ink.opacity(isIntervals ? 0.2 : 0.12))
                Capsule().fill(isIntervals ? ink : configuration.mode == .rest ? TimerTheme.blue : TimerTheme.orange)
                    .frame(width: max(0, geometry.size.width * snapshot.progress))
            }
            .frame(height: 10)
            .accessibilityElement()
            .accessibilityLabel("Interval progress")
            .accessibilityValue(snapshot.progress.formatted(.percent.precision(.fractionLength(0))))
            ViewThatFits(in: .horizontal) {
                HStack { Text(leftCaption); Spacer(); Text(rightCaption) }
                VStack(alignment: .leading) { Text(leftCaption); Text(rightCaption) }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(TimerTheme.body(16, strong: true))
            .foregroundStyle(isIntervals ? ink.opacity(0.8) : TimerTheme.secondary)
        }
        .foregroundStyle(ink)
    }

    private var leftCaption: String {
        if isIntervals {
            if snapshot.phase == .rest {
                return "Next: Work \(ClockText.compact(seconds: configuration.workSeconds))"
            }
            if snapshot.round == configuration.rounds {
                return "Next: Finish"
            }
            return "Next: Rest \(ClockText.compact(seconds: configuration.restSeconds))"
        }
        if configuration.mode == .amrap {
            return "Remaining"
        }
        return "\(ClockText.compact(seconds: elapsed)) elapsed"
    }

    private var rightCaption: String {
        let total = ClockText.compact(seconds: configuration.totalSeconds)
        if isIntervals {
            return "\(ClockText.compact(seconds: elapsed)) / \(total)"
        }
        return "\(total) \(configuration.mode == .rest ? "rest" : "total")"
    }
}
