import SwiftUI

/// Minute and second wheels to the second in every mode, finer than the ± buttons, or one wheel for rounds. The
/// second wheel lists only the seconds inside the field's limits for the selected minute, so the wheels always show
/// the stored value; the draft clamps a minute change that leaves the limits.
struct DurationWheel: View {
    let field: WorkoutField
    @Binding var draft: WorkoutDraft

    private var mode: WorkoutMode {
        draft.mode
    }

    private var value: Int {
        draft.value(for: field)
    }

    var body: some View {
        VStack(spacing: 4) {
            Text(field.text(value))
                .font(TimerTheme.digits(56))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .accessibilityLabel(Text(field.title(for: mode)))
                .accessibilityValue(field.spokenText(value))
            if field == .rounds {
                Picker(selection: rounds) {
                    ForEach(Array(field.range(for: mode)), id: \.self) { Text(ClockText.count($0)).tag($0) }
                } label: {
                    Text(field.title(for: mode))
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: 160)
                .accessibilityIdentifier("setup.rounds")
            } else {
                durationWheels
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var durationWheels: some View {
        HStack(alignment: .center, spacing: 0) {
            column {
                Picker("Minutes", selection: minutes) {
                    ForEach(Array(field.minuteOptions(for: mode)), id: \.self) { Text(ClockText.count($0)).tag($0) }
                }
                .accessibilityIdentifier("setup.\(field.rawValue).minutes")
            } caption: {
                Text("Minutes")
            }
            Text(verbatim: ":")
                .font(TimerTheme.digits(32))
                .accessibilityHidden(true)
            column {
                Picker("Seconds", selection: seconds) {
                    ForEach(Array(field.secondOptions(minute: value / 60, for: mode)), id: \.self) {
                        Text(ClockText.twoDigits($0)).tag($0)
                    }
                }
                // A new minute can change the valid seconds; rebuild the wheel so it shows the stored value.
                .id(value / 60)
                .accessibilityIdentifier("setup.\(field.rawValue).seconds")
            } caption: {
                Text("Seconds")
            }
        }
    }

    private func column(@ViewBuilder wheel: () -> some View, @ViewBuilder caption: () -> some View) -> some View {
        VStack(spacing: 0) {
            wheel()
                .pickerStyle(.wheel)
                .frame(maxWidth: 120)
            caption()
                .textCase(.uppercase)
                .font(TimerTheme.body(13, strong: true))
                .tracking(2)
                .foregroundStyle(TimerTheme.secondary)
                .accessibilityHidden(true)
        }
    }

    private var rounds: Binding<Int> {
        Binding(get: { value }, set: { draft.set($0, for: field) })
    }

    private var minutes: Binding<Int> {
        Binding(get: { value / 60 }, set: { draft.setMinutes($0, for: field) })
    }

    private var seconds: Binding<Int> {
        Binding(get: { value % 60 }, set: { draft.setSeconds($0, for: field) })
    }
}
