import SwiftUI

/// Minute and second wheels in a field's step, or one wheel for rounds. Every combination snaps into the field's
/// limits with `WorkoutField.clamped`, so the editor cannot produce a workout that cannot start.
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
            let seconds = field.secondOptions(for: mode)
            if !seconds.isEmpty {
                Text(verbatim: ":")
                    .font(TimerTheme.digits(32))
                    .accessibilityHidden(true)
                column {
                    Picker("Seconds", selection: self.seconds) {
                        ForEach(seconds, id: \.self) { Text(ClockText.twoDigits($0)).tag($0) }
                    }
                    .accessibilityIdentifier("setup.\(field.rawValue).seconds")
                } caption: {
                    Text("Seconds")
                }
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
