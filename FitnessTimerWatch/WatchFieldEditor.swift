import SwiftUI

struct WatchFieldEditor: View {
    @Binding var draft: WorkoutDraft
    let field: WorkoutField
    @Environment(\.dismiss) private var dismiss
    @FocusState private var crownFocused: Bool

    private var number: Int {
        draft.value(for: field)
    }

    private var crownValue: Binding<Double> {
        Binding(get: { Double(number) }, set: { draft.set(Int($0.rounded()), for: field) })
    }

    var body: some View {
        VStack(spacing: 6) {
            Text(field.text(number))
                .font(TimerTheme.digits(48))
                .lineLimit(1).minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityLabel(Text(field.title(for: draft.mode)))
                .accessibilityValue(field.spokenText(number))
                .accessibilityIdentifier("setup.\(field.rawValue)")
                .focusable()
                .focused($crownFocused)
                .digitalCrownRotation(crownValue,
                                      from: Double(field.crownRange(for: draft.mode).lowerBound),
                                      through: Double(field.crownRange(for: draft.mode).upperBound),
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
        Button {
            draft.adjust(field, direction: direction)
            crownFocused = true
        } label: {
            Image(systemName: direction > 0 ? "plus" : "minus")
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.bordered)
        .disabled(!draft.canAdjust(field, direction: direction))
        .accessibilityLabel(direction > 0 ? Text("Increase \(field.title(for: draft.mode))")
            : Text("Decrease \(field.title(for: draft.mode))"))
        .accessibilityIdentifier("\(field.rawValue).\(direction > 0 ? "increase" : "decrease")")
    }
}
