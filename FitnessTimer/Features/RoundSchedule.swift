import SwiftUI

struct RoundSchedule: View {
    let configuration: WorkoutConfiguration
    let snapshot: TimerSnapshot
    let height: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("ROUNDS").font(TimerTheme.body(14, strong: true)).tracking(2)
                .foregroundStyle(TimerTheme.secondary)
            ScrollView {
                LazyVStack(spacing: 8) {
                    let entries = RoundScheduleEntry.schedule(configuration: configuration, snapshot: snapshot)
                    ForEach(Array(entries.enumerated()), id: \.offset) { index, entry in
                        let isCurrent = if case .current = entry {
                            true
                        } else {
                            false
                        }
                        HStack {
                            Text("Round \(index + 1)")
                            Spacer()
                            value(entry)
                        }
                        .font(TimerTheme.body(18, strong: isCurrent))
                        .padding(12)
                        .foregroundStyle(isCurrent ? TimerTheme.background : TimerTheme.secondary)
                        .background(isCurrent ? TimerTheme.orange : .clear, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
        .padding(20)
        .frame(height: height)
        .background(TimerTheme.surface, in: RoundedRectangle(cornerRadius: 28))
    }

    private func value(_ entry: RoundScheduleEntry) -> Text {
        switch entry {
        case .finished:
            Text(LocalizedStringResource("round.finished", defaultValue: "Done",
                                         comment: "Status of a finished round in the round list"))
        case let .current(seconds), let .upcoming(seconds):
            Text(ClockText.compact(seconds: seconds)).accessibilityLabel(ClockText.spoken(seconds: seconds))
        }
    }
}
