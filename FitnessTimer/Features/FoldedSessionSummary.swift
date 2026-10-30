import SwiftUI

/// Secondary context for active fold regions; every workout control stays in the primary region.
struct FoldedSessionSummary: View {
    let mode: WorkoutMode
    @Bindable var session: TimerSession
    let draft: WorkoutDraft

    private var configuration: WorkoutConfiguration {
        session.status == .ready ? (try? draft.configuration()) ?? .defaults(for: mode) : session.configuration
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("SESSION").font(TimerTheme.body(14, strong: true)).tracking(3)
                    .foregroundStyle(TimerTheme.secondary)
                Text(mode.title).font(TimerTheme.digits(64, bold: true))
                if session.status == .ready {
                    Text(draft.summary).font(TimerTheme.digits(64))
                } else {
                    Text(session.status == .paused ? "Paused" : session.snapshot.phase.title)
                        .font(TimerTheme.body(24, strong: true))
                    if mode == .amrap {
                        LabeledContent("Completed rounds", value: String(session.countedRounds))
                    } else if mode.hasRounds {
                        LabeledContent("Round", value: "\(session.snapshot.round) of \(configuration.rounds)")
                    }
                    if mode != .rest {
                        LabeledContent("Remaining",
                                       value: ClockText.compact(seconds: session.snapshot.workoutRemainingSeconds ?? 0))
                    }
                }
                if mode == .rest {
                    LabeledContent("Rest duration", value: ClockText.compact(seconds: configuration.restSeconds))
                } else {
                    LabeledContent("Workout time", value: ClockText.compact(seconds: configuration.totalSeconds ?? 0))
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(TimerTheme.chalk)
        .background(TimerTheme.surface)
    }
}
