import SwiftUI

struct WorkoutSetupView: View {
    @Binding var draft: WorkoutDraft
    @Bindable var session: TimerSession
    let selectMode: (WorkoutMode) -> Void
    @State private var editingField: WorkoutField?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(spacing: 20) {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .trailing, spacing: 12) {
                    modePicker
                    SoundButton(session: session, filled: true)
                }
            } else {
                HStack(spacing: 10) { modePicker; SoundButton(session: session, filled: true) }
            }
            Spacer(minLength: 24)
            summary
            Spacer(minLength: 24)
            VStack(spacing: 10) {
                ForEach(draft.fields) { field in stepper(field) }
            }
            if let message = draft.validationMessage {
                Label(message, systemImage: "exclamationmark.circle")
                    .foregroundStyle(TimerTheme.orange)
                    .accessibilityIdentifier("setup.error")
            }
            Button {
                guard let configuration = try? draft.configuration() else { return }
                session.start(configuration)
            } label: {
                Label("START", systemImage: "play.fill").tracking(2)
            }
            .buttonStyle(WorkoutButtonStyle(fill: TimerTheme.orange))
            .disabled(draft.validationMessage != nil)
            .accessibilityIdentifier("timer.start")
        }
        .frame(maxWidth: 800)
        .frame(maxWidth: .infinity)
        .sheet(item: $editingField) { field in editor(field) }
    }

    private var modePicker: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 4)) : AnyLayout(HStackLayout(spacing: 4))
        return layout {
            ForEach(WorkoutMode.allCases) { mode in
                Button { selectMode(mode) } label: {
                    Text(mode.title)
                        .font(TimerTheme.body(15, strong: true))
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                        .minimumScaleFactor(dynamicTypeSize.isAccessibilitySize ? 1 : 0.65)
                        .frame(minWidth: 44, maxWidth: .infinity, minHeight: 48)
                        .background(draft.mode == mode ? TimerTheme.chalk : .clear,
                                    in: RoundedRectangle(cornerRadius: 12))
                        .foregroundStyle(draft.mode == mode ? TimerTheme.background : TimerTheme.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("mode.\(mode.rawValue)")
                .accessibilityAddTraits(draft.mode == mode ? .isSelected : [])
            }
        }
        .padding(4)
        .background(TimerTheme.surface, in: RoundedRectangle(cornerRadius: 16))
    }

    private var summary: some View {
        VStack(spacing: 6) {
            Text(draft.mode.title.uppercased())
                .font(TimerTheme.body(14, strong: true))
                .tracking(3)
                .foregroundStyle(TimerTheme.secondary)
                .accessibilityIdentifier("setup.title")
                .accessibilityAddTraits(.isHeader)
            Text(draft.summary)
                .font(TimerTheme.digits(82))
                .lineLimit(1)
                .minimumScaleFactor(0.4)
            Text(summaryDetail)
                .foregroundStyle(TimerTheme.secondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }

    private var summaryDetail: String {
        guard let configuration = try? draft.configuration() else { return "Check your settings" }
        switch draft.mode {
        case .emom: return "\(ClockText.compact(seconds: configuration.totalSeconds ?? 0)) total"
        case .amrap: return "Count rounds as you go"
        case .rest: return "Untimed work · timed rest · repeat"
        case .intervals:
            let total = ClockText.compact(seconds: configuration.totalSeconds ?? 0)
            return "× \(configuration.rounds) · \(total) total"
        }
    }

    private func stepper(_ field: WorkoutField) -> some View {
        HStack(spacing: 12) {
            adjustButton(field, direction: -1)
            Button { editingField = field } label: {
                VStack(spacing: 2) {
                    Text(field.title(for: draft.mode).uppercased())
                        .font(TimerTheme.body(13, strong: true))
                        .tracking(2)
                        .foregroundStyle(TimerTheme.secondary)
                    Text(fieldValue(field)).font(TimerTheme.digits(44))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                .frame(maxWidth: .infinity, minHeight: 64)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Edit \(field.title(for: draft.mode))")
            .accessibilityValue(fieldValue(field))
            .accessibilityIdentifier("edit.\(field.rawValue)")
            adjustButton(field, direction: 1)
        }
        .padding(12)
        .background(TimerTheme.surface, in: RoundedRectangle(cornerRadius: 20))
    }

    private func fieldValue(_ field: WorkoutField) -> String {
        guard let number = Int(draft.text(for: field)) else { return "—" }
        return field == .rounds ? String(number) : ClockText.compact(seconds: number)
    }

    private func adjustButton(_ field: WorkoutField, direction: Int) -> some View {
        let range = field.range(for: draft.mode)
        let value = Int(draft.text(for: field)) ?? range.lowerBound
        return Button { draft.adjust(field, direction: direction) } label: {
            Image(systemName: direction > 0 ? "plus" : "minus")
                .font(.title2.weight(.semibold))
                .frame(width: 56, height: 64)
                .background(TimerTheme.raised, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .disabled(direction > 0 ? value >= range.upperBound : value <= range.lowerBound)
        .opacity((direction > 0 ? value >= range.upperBound : value <= range.lowerBound) ? 0.35 : 1)
        .accessibilityLabel("\(direction > 0 ? "Increase" : "Decrease") \(field.title(for: draft.mode))")
        .accessibilityIdentifier("\(field.rawValue).\(direction > 0 ? "increase" : "decrease")")
    }

    private func editor(_ field: WorkoutField) -> some View {
        NavigationStack {
            Form {
                TextField(field == .rounds ? "Rounds" : "Seconds", text: Binding(
                    get: { draft.text(for: field) }, set: { draft.setText($0, for: field) }))
                    .keyboardType(.numberPad)
                    .accessibilityIdentifier(field.inputIdentifier)
                if let message = draft.validationMessage {
                    Text(message).accessibilityIdentifier("setup.error")
                }
            }
            .navigationTitle(field.title(for: draft.mode))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { editingField = nil }.accessibilityIdentifier("setup.done")
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
