import SwiftUI

/// Secondary context for active fold regions; every workout control stays in the primary region.
struct FoldedSessionSummary: View {
    @Bindable var session: TimerSession
    let draft: WorkoutDraft

    private var mode: WorkoutMode {
        draft.mode
    }

    private var configuration: WorkoutConfiguration {
        session.status == .ready ? draft.configuration : session.configuration
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("SESSION").font(TimerTheme.body(14, strong: true)).tracking(3)
                    .foregroundStyle(TimerTheme.secondary)
                Text(mode.title).font(TimerTheme.digits(64, bold: true))
                if session.status == .ready {
                    Text(draft.configuration.summary()).font(TimerTheme.digits(64))
                        .accessibilityLabel(Text(configuration.spokenSummary))
                } else {
                    Text(session.status == .paused ? "Paused" : session.snapshot.phase.title)
                        .font(TimerTheme.body(24, strong: true))
                    if mode == .amrap {
                        LabeledContent("Completed rounds", value: session.countedRounds.formatted())
                    } else if mode.hasRounds {
                        LabeledContent("Round") {
                            Text("\(session.snapshot.round) of \(configuration.rounds)",
                                 comment: "Current round of all rounds")
                        }
                    }
                    if mode != .rest {
                        duration("Remaining", seconds: session.snapshot.workoutRemainingSeconds ?? 0)
                    }
                }
                if mode == .rest {
                    duration("Rest duration", seconds: configuration.restSeconds)
                } else {
                    duration("Workout time", seconds: configuration.totalSeconds ?? 0)
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(TimerTheme.chalk)
        .background(TimerTheme.surface)
    }

    private func duration(_ title: LocalizedStringKey, seconds: Int) -> some View {
        LabeledContent(title) {
            Text(ClockText.compact(seconds: seconds)).accessibilityLabel(ClockText.spoken(seconds: seconds))
        }
    }
}
