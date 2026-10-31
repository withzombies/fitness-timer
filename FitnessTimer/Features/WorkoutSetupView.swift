import SwiftUI

struct WorkoutSetupView: View {
    @Binding var draft: WorkoutDraft
    @Bindable var session: TimerSession
    let library: WorkoutLibrary
    let selectMode: (WorkoutMode) -> Void
    let availableSize: CGSize
    @State private var editingField: WorkoutField?
    @State private var showsPresets = false
    @State private var headerWidth: CGFloat = 0
    @State private var pickerIdealWidth: CGFloat = 0
    @State private var cueButtonsWidth: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var compact: Bool {
        availableSize.height < 700
    }

    private var fieldLayout: AnyLayout {
        availableSize.width >= 540 && availableSize.width > availableSize.height && !dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(HStackLayout(spacing: 10)) : AnyLayout(VStackLayout(spacing: 10))
    }

    var body: some View {
        VStack(spacing: compact ? 8 : 20) {
            if stacksHeader {
                VStack(alignment: .trailing, spacing: 12) {
                    modePicker
                    HStack(spacing: 10) { presetsButton; HeaderButtons(session: session, filled: true) }
                }
            } else {
                HStack(spacing: 10) {
                    modePicker
                    if cuesFitInHeader {
                        HeaderButtons(session: session, filled: true)
                    }
                }
                .frame(maxWidth: .infinity)
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { headerWidth = $0 }
                .background {
                    // Measures the labels at full size, so the decision follows the language and text size.
                    ZStack {
                        modePicker
                            .fixedSize()
                            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { pickerIdealWidth = $0 }
                        HeaderButtons(session: session, filled: true)
                            .fixedSize()
                            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { cueButtonsWidth = $0 }
                    }
                    .hidden()
                    .accessibilityHidden(true)
                }
            }
            if !compact {
                Spacer(minLength: 0)
            }
            summary
            if !compact {
                Spacer(minLength: 0)
            }
            fieldLayout {
                ForEach(draft.fields) { field in stepper(field) }
            }
            if let message = draft.validationMessage {
                Label { Text(message) } icon: { Image(systemName: "exclamationmark.circle") }
                    .foregroundStyle(TimerTheme.orange)
                    .accessibilityIdentifier("setup.error")
            }
            VStack(spacing: 8) {
                if stacksHeader {
                    startButton
                } else {
                    // Beside START, these buttons keep the header to one row on narrow phones.
                    HStack(spacing: 10) {
                        if !cuesFitInHeader {
                            HeaderButtons(session: session, filled: true)
                        }
                        presetsButton
                        startButton
                    }
                }
                ScreenMirroringHint()
            }
        }
        .frame(maxWidth: 800)
        .frame(maxWidth: .infinity)
        .sheet(item: $editingField) { field in editor(field) }
        .sheet(isPresented: $showsPresets) {
            PresetsView(library: library, current: try? draft.configuration(), load: load) { preset in
                load(preset)
                session.start(preset.configuration)
            }
        }
    }

    /// Large text and very narrow windows stack the header, which leaves room for the presets button there.
    private var stacksHeader: Bool {
        dynamicTypeSize.isAccessibilitySize || availableSize.width < 340
    }

    /// The header buttons share the header row only when every mode label fits there at full size.
    private var cuesFitInHeader: Bool {
        headerWidth == 0 || pickerIdealWidth + 10 + cueButtonsWidth <= headerWidth
    }

    private var startButton: some View {
        Button {
            guard let configuration = try? draft.configuration() else { return }
            session.start(configuration)
        } label: {
            Label("START", systemImage: "play.fill")
                .tracking(2)
                .lineLimit(1)
                // Long translations shrink rather than cut off the primary action.
                .allowsTightening(true)
                .minimumScaleFactor(0.4)
        }
        .buttonStyle(WorkoutButtonStyle(fill: TimerTheme.orange, compact: compact))
        .disabled(draft.validationMessage != nil)
        .accessibilityIdentifier("timer.start")
    }

    private var presetsButton: some View {
        Button { showsPresets = true } label: {
            Image(systemName: "bookmark.fill")
                .font(.title3)
                .frame(width: 56, height: 56)
                .background(TimerTheme.surface, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Presets")
        .accessibilityIdentifier("presets.open")
    }

    /// Fills the setup from a preset. Another mode's preset is stored first, then that mode is selected.
    private func load(_ preset: WorkoutPreset) {
        if preset.configuration.mode == draft.mode {
            draft = WorkoutDraft(configuration: preset.configuration)
        } else {
            library.remember(preset.configuration)
            selectMode(preset.configuration.mode)
        }
    }

    private var modePicker: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 4)) : AnyLayout(SegmentRow(spacing: 4))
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
            Text(draft.mode.title)
                .font(TimerTheme.body(14, strong: true))
                .tracking(3)
                .foregroundStyle(TimerTheme.secondary)
                .accessibilityIdentifier("setup.title")
                .accessibilityAddTraits(.isHeader)
            Text(draft.mode.subtitle)
                .font(TimerTheme.body(14, strong: false))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("setup.subtitle")
            Text(draft.summary())
                .font(TimerTheme.digits(compact ? 36 : 82))
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .accessibilityLabel(spokenSummary)
                .accessibilityIdentifier("setup.summary")
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }

    private var spokenSummary: Text {
        guard let configuration = try? draft.configuration() else { return Text(draft.summary()) }
        return Text(configuration.spokenSummary)
    }

    private func stepper(_ field: WorkoutField) -> some View {
        HStack(spacing: compact ? 8 : 12) {
            adjustButton(field, direction: -1)
            Button { editingField = field } label: {
                VStack(spacing: 2) {
                    Text(field.title(for: draft.mode))
                        .textCase(.uppercase)
                        .font(TimerTheme.body(13, strong: true))
                        .tracking(2)
                        .foregroundStyle(TimerTheme.secondary)
                    Text(fieldValue(field)).font(TimerTheme.digits(compact ? 32 : 44))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                .frame(maxWidth: .infinity, minHeight: compact ? 52 : 64)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Edit \(field.title(for: draft.mode))")
            .accessibilityValue(spokenValue(field))
            .accessibilityIdentifier("edit.\(field.rawValue)")
            adjustButton(field, direction: 1)
        }
        .padding(compact ? 8 : 12)
        .background(TimerTheme.surface, in: RoundedRectangle(cornerRadius: 20))
    }

    private func fieldValue(_ field: WorkoutField) -> String {
        guard let number = Int(draft.text(for: field)) else { return "—" }
        return field == .rounds ? ClockText.count(number) : ClockText.compact(seconds: number)
    }

    private func spokenValue(_ field: WorkoutField) -> String {
        guard let number = Int(draft.text(for: field)) else { return "—" }
        return field == .rounds ? number.formatted() : ClockText.spoken(seconds: number)
    }

    private func adjustButton(_ field: WorkoutField, direction: Int) -> some View {
        let range = field.range(for: draft.mode)
        let value = Int(draft.text(for: field)) ?? range.lowerBound
        return Button { draft.adjust(field, direction: direction) } label: {
            Image(systemName: direction > 0 ? "plus" : "minus")
                .font(.title2.weight(.semibold))
                .frame(width: compact ? 44 : 56, height: compact ? 44 : 64)
                .background(TimerTheme.raised, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .disabled(direction > 0 ? value >= range.upperBound : value <= range.lowerBound)
        .opacity((direction > 0 ? value >= range.upperBound : value <= range.lowerBound) ? 0.35 : 1)
        .accessibilityLabel(direction > 0 ? Text("Increase \(field.title(for: draft.mode))")
            : Text("Decrease \(field.title(for: draft.mode))"))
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
            .navigationTitle(Text(field.title(for: draft.mode)))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { editingField = nil }.accessibilityIdentifier("setup.done")
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// One row of segments sized by `SegmentWidths`. An `HStack` gives flexible segments equal widths, which shrank a long
/// label ("INTERVALLES") to the width of a short one ("EMOM") while the short one had space to spare.
private struct SegmentRow: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        let ideals = subviews.map { $0.sizeThatFits(.unspecified).width }
        let gaps = spacing * CGFloat(max(subviews.count - 1, 0))
        // With no width, or an infinite one, the row takes its ideal width.
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? ideals.reduce(gaps, +)
        let widths = SegmentWidths.fitting(ideals, in: width - gaps)
        let height = zip(subviews, widths)
            .map { $0.sizeThatFits(ProposedViewSize(width: $1, height: proposal.height)).height }
            .max() ?? 0
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        let gaps = spacing * CGFloat(max(subviews.count - 1, 0))
        let ideals = subviews.map { $0.sizeThatFits(.unspecified).width }
        var leading = bounds.minX
        for (subview, width) in zip(subviews, SegmentWidths.fitting(ideals, in: bounds.width - gaps)) {
            subview.place(at: CGPoint(x: leading, y: bounds.minY),
                          proposal: ProposedViewSize(width: width, height: bounds.height))
            leading += width + spacing
        }
    }
}
