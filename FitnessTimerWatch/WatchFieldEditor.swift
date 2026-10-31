import SwiftUI

struct WatchFieldEditor: View {
    @Binding var draft: WorkoutDraft
    let field: WorkoutField
    @Environment(\.dismiss) private var dismiss
    @FocusState private var crownFocused: Bool

    private var number: Int {
        Int(draft.text(for: field)) ?? field.range(for: draft.mode).lowerBound
    }

    private var crownValue: Binding<Double> {
        Binding(get: { Double(number) }, set: { value in
            let range = field.range(for: draft.mode)
            let step = field.step(for: draft.mode)
            let rounded = Int((value / Double(step)).rounded()) * step
            draft.setText(String(min(range.upperBound, max(range.lowerBound, rounded))), for: field)
        })
    }

    static func value(_ draft: WorkoutDraft, field: WorkoutField) -> String {
        guard let number = Int(draft.text(for: field)) else { return "—" }
        return field == .rounds ? ClockText.count(number) : ClockText.compact(seconds: number)
    }

    static func spokenValue(_ draft: WorkoutDraft, field: WorkoutField) -> String {
        guard let number = Int(draft.text(for: field)) else { return "—" }
        return field == .rounds ? number.formatted() : ClockText.spoken(seconds: number)
    }

    var body: some View {
        VStack(spacing: 6) {
            Text(Self.value(draft, field: field))
                .font(TimerTheme.digits(48))
                .lineLimit(1).minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityLabel(Text(field.title(for: draft.mode)))
                .accessibilityValue(Self.spokenValue(draft, field: field))
                .accessibilityIdentifier("setup.\(field.rawValue)")
                .focusable()
                .focused($crownFocused)
                .digitalCrownRotation(crownValue,
                                      from: Double(field.range(for: draft.mode).lowerBound),
                                      through: Double(field.range(for: draft.mode).upperBound),
                                      by: Double(field.step(for: draft.mode)),
                                      sensitivity: .low, isContinuous: false,
                                      isHapticFeedbackEnabled: true)
            HStack {
                adjustment(direction: -1)
                adjustment(direction: 1)
            }
            Button("Done") { dismiss() }
                .accessibilityIdentifier("setup.done")
        }
        .scenePadding(.horizontal)
        .navigationTitle(Text(field.title(for: draft.mode)))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { crownFocused = true }
    }

    private func adjustment(direction: Int) -> some View {
        let range = field.range(for: draft.mode)
        return Button {
            draft.adjust(field, direction: direction)
            crownFocused = true
        } label: {
            Image(systemName: direction > 0 ? "plus" : "minus")
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.bordered)
        .disabled(direction > 0 ? number >= range.upperBound : number <= range.lowerBound)
        .accessibilityLabel(direction > 0 ? Text("Increase \(field.title(for: draft.mode))")
            : Text("Decrease \(field.title(for: draft.mode))"))
        .accessibilityIdentifier("\(field.rawValue).\(direction > 0 ? "increase" : "decrease")")
    }
}
