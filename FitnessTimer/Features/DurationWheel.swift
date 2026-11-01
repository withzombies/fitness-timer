import SwiftUI

/// Minute and second wheels to the second in every mode, finer than the ± buttons, or one wheel for rounds. The
/// second wheel lists only the seconds inside the field's limits for the selected minute, so the wheels always show
/// the stored value; a minute change that leaves the limits is clamped with `WorkoutField.clamped`.
struct DurationWheel: View {
    let field: WorkoutField
    let mode: WorkoutMode
    @Binding var value: Int

    var body: some View {
        VStack(spacing: 4) {
            Text(field == .rounds ? ClockText.count(value) : ClockText.compact(seconds: value))
                .font(TimerTheme.digits(56))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .accessibilityLabel(Text(field.title(for: mode)))
                .accessibilityValue(field == .rounds ? value.formatted() : ClockText.spoken(seconds: value))
                .accessibilityIdentifier("setup.\(field.rawValue).value")
            if field == .rounds {
                Picker(selection: $value) {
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

    private var minutes: Binding<Int> {
        Binding(get: { value / 60 }, set: { value = field.clamped($0 * 60 + value % 60, for: mode) })
    }

    private var seconds: Binding<Int> {
        Binding(get: { value % 60 }, set: { value = field.clamped(value / 60 * 60 + $0, for: mode) })
    }
}
