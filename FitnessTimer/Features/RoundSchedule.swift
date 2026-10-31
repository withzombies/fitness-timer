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
                    ForEach(1 ... configuration.rounds, id: \.self) { round in
                        HStack {
                            Text("Round \(round)")
                            Spacer()
                            scheduleValue(round)
                        }
                        .font(TimerTheme.body(18, strong: round == snapshot.round))
                        .padding(12)
                        .foregroundStyle(round == snapshot.round ? TimerTheme.background : TimerTheme.secondary)
                        .background(round == snapshot.round ? TimerTheme.orange : .clear,
                                    in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
        .padding(20)
        .frame(height: height)
        .background(TimerTheme.surface, in: RoundedRectangle(cornerRadius: 28))
    }

    private func scheduleValue(_ round: Int) -> Text {
        if round < snapshot.round {
            return Text(LocalizedStringResource("round.finished", defaultValue: "Done",
                                                comment: "Status of a finished round in the round list"))
        }
        let seconds = round == snapshot.round ? (snapshot.remainingSeconds ?? 0) : configuration.workSeconds
        return Text(ClockText.compact(seconds: seconds)).accessibilityLabel(ClockText.spoken(seconds: seconds))
    }
}
