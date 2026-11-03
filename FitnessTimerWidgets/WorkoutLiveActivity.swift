import ActivityKit
import SwiftUI
import WidgetKit

/// The iPhone workout on the Lock Screen, in StandBy, in the Dynamic Island, and as the small copy in the Apple
/// Watch Smart Stack and CarPlay. The system draws every clock, so the digits move while the app is suspended.
/// Every system timer has a bounded width: unbounded, it asks for so much space that the card draws nothing.
struct WorkoutLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutActivityAttributes.self) { context in
            WorkoutActivityCard(display: WorkoutActivityDisplay(state: context.state, isStale: context.isStale))
                .activityBackgroundTint(TimerTheme.background)
                .activitySystemActionForegroundColor(TimerTheme.chalk)
        } dynamicIsland: { context in
            let display = WorkoutActivityDisplay(state: context.state, isStale: context.isStale)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 0) {
                        ModeName(display: display)
                        PhaseLine(display: display, size: 24)
                        NextLine(display: display, size: 18)
                    }
                    .padding(.leading, 6)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    MainClock(display: display, size: 40)
                        .padding(.trailing, 6)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if let round = display.round {
                        Text(round)
                            .font(TimerTheme.body(15))
                            .foregroundStyle(TimerTheme.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 6)
                    }
                }
            } compactLeading: {
                ModeMark(display: display)
            } compactTrailing: {
                CompactClock(display: display)
            } minimal: {
                CompactClock(display: display)
            }
            .keylineTint(TimerTheme.chalk)
        }
        .supplementalActivityFamilies([.small])
    }
}

/// The Lock Screen and StandBy card, and the small Smart Stack and CarPlay layout.
private struct WorkoutActivityCard: View {
    let display: WorkoutActivityDisplay
    @Environment(\.activityFamily) private var family

    var body: some View {
        switch family {
        case .small:
            VStack(alignment: .leading, spacing: 0) {
                PhaseLine(display: display, size: 18)
                NextLine(display: display, size: 16)
                MainClock(display: display, size: 34)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
        default:
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    ModeName(display: display)
                    PhaseLine(display: display, size: 30)
                    NextLine(display: display, size: 22)
                    if let round = display.round {
                        Text(round)
                            .font(TimerTheme.body(15))
                            .foregroundStyle(TimerTheme.chalk)
                    }
                }
                Spacer(minLength: 0)
                MainClock(display: display, size: 52)
            }
            .padding(14)
        }
    }
}

private struct ModeName: View {
    let display: WorkoutActivityDisplay

    var body: some View {
        Text(display.mode)
            .font(TimerTheme.body(15, strong: true))
            .foregroundStyle(TimerTheme.secondary)
    }
}

/// The phase name in its colour with its own countdown, or "Paused", "Complete" or the out-of-date line.
private struct PhaseLine: View {
    let display: WorkoutActivityDisplay
    let size: CGFloat

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(display.headline)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
            if let phaseClock = display.phaseClock {
                ActivityClock(clock: phaseClock, pausedAt: display.pausedAt)
                    .frame(maxWidth: size * 2.4, alignment: .leading)
            }
        }
        .font(TimerTheme.digits(size, bold: true))
        .foregroundStyle(display.tint.accent)
    }
}

/// Rest mode: the work that follows, which starts counting when the phase above reaches 0:00.
private struct NextLine: View {
    let display: WorkoutActivityDisplay
    let size: CGFloat

    var body: some View {
        if let headline = display.nextHeadline, let clock = display.nextClock {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(headline)
                ActivityClock(clock: clock, pausedAt: display.pausedAt)
                    .frame(maxWidth: size * 2.4, alignment: .leading)
            }
            .font(TimerTheme.digits(size, bold: true))
            .foregroundStyle(TimerTheme.secondary)
        }
    }
}

/// The large clock: the workout's time remaining, or the phase clock in Rest mode.
private struct MainClock: View {
    let display: WorkoutActivityDisplay
    let size: CGFloat

    var body: some View {
        if let clock = display.clock {
            VStack(alignment: .trailing, spacing: 0) {
                if display.clockIsWorkoutTime {
                    Text("Time remaining")
                        .font(TimerTheme.body(13))
                        .foregroundStyle(TimerTheme.secondary)
                }
                ActivityClock(clock: clock, pausedAt: display.pausedAt)
                    .font(TimerTheme.digits(size, bold: true))
                    .foregroundStyle(TimerTheme.chalk)
                    .frame(maxWidth: size * 3, alignment: .trailing)
            }
        }
    }
}

/// The compact and minimal Dynamic Island clock, narrow enough to sit beside the camera.
private struct CompactClock: View {
    let display: WorkoutActivityDisplay

    var body: some View {
        if let clock = display.compactClock {
            ActivityClock(clock: clock, pausedAt: display.pausedAt)
                .font(TimerTheme.digits(17, bold: true))
                .foregroundStyle(display.compactTint.accent)
                .frame(maxWidth: 56)
        } else {
            Image(systemName: "checkmark")
                .foregroundStyle(TimerTheme.chalk)
                .accessibilityLabel(Text(display.headline))
        }
    }
}

/// The mode symbol, or a pause symbol. A phase colour would stay after the phase ends; these never go out of date.
private struct ModeMark: View {
    let display: WorkoutActivityDisplay

    var body: some View {
        Image(systemName: display.pausedAt == nil ? display.symbol : "pause.fill")
            .foregroundStyle(TimerTheme.orange)
            .accessibilityLabel(Text(display.pausedAt == nil ? display.mode : display.headline))
    }
}

/// A clock the system moves by itself. A paused clock is plain text, because the system timer does not stop at
/// its pause time on the card. The callers' digit font is already monospaced. Every running clock is an interval
/// timer: a date timer (`style: .timer`) reads "<1 minute" on the Always-On display.
private struct ActivityClock: View {
    let clock: WorkoutActivityDisplay.Clock
    let pausedAt: Date?

    var body: some View {
        if let pausedAt {
            let seconds = clock.seconds(at: pausedAt)
            Text(verbatim: ClockText.compact(seconds: seconds))
                .accessibilityLabel(ClockText.spoken(seconds: seconds))
        } else {
            switch clock {
            case let .countdown(range):
                Text(timerInterval: range, countsDown: true)
            case let .countUp(start):
                Text(timerInterval: start ... .distantFuture, countsDown: false)
            }
        }
    }
}

private extension PhaseTint {
    var accent: Color {
        switch self {
        case .neutral: TimerTheme.chalk
        case .work: TimerTheme.orange
        case .rest: TimerTheme.blue
        }
    }
}
