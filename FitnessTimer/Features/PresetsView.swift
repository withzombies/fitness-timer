import SwiftUI

/// Lists the saved presets and saves the current setup. Shown only from the setup screen, so presets
/// cannot change while a workout is running or paused.
struct PresetsView: View {
    let library: WorkoutLibrary
    /// The current setup, or nil while it is not valid.
    let current: WorkoutConfiguration?
    let load: (WorkoutPreset) -> Void
    let start: (WorkoutPreset) -> Void
    @State private var naming: PresetNaming?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        naming = .new
                    } label: {
                        Label("Save current setup", systemImage: "plus.circle.fill")
                            .font(TimerTheme.body(17, strong: true))
                    }
                    .disabled(current == nil)
                    .accessibilityIdentifier("presets.save")
                } footer: {
                    footer
                        .font(TimerTheme.body(14))
                        .foregroundStyle(TimerTheme.secondary)
                }
                .listRowBackground(TimerTheme.surface)

                Section {
                    if library.presets.all.isEmpty {
                        Text("No presets yet.")
                            .foregroundStyle(TimerTheme.secondary)
                            .accessibilityIdentifier("presets.empty")
                    }
                    ForEach(library.presets.all) { preset in
                        PresetRow(preset: preset, load: { dismiss(); load(preset) },
                                  start: { dismiss(); start(preset) },
                                  rename: { naming = .rename(preset.id, preset.name) },
                                  delete: { library.deletePreset(preset.id) })
                    }
                } header: {
                    Text("Saved").font(TimerTheme.body(14, strong: true)).foregroundStyle(TimerTheme.secondary)
                }
                .listRowBackground(TimerTheme.surface)
            }
            .scrollContentBackground(.hidden)
            .background(TimerTheme.background.ignoresSafeArea())
            .navigationTitle("Presets")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink {
                        AppInformationView()
                    } label: {
                        Label("Help and Privacy", systemImage: "info.circle")
                            .labelStyle(.iconOnly)
                    }
                    .accessibilityIdentifier("help.open")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }.accessibilityIdentifier("presets.done")
                }
            }
            .navigationDestination(item: $naming) { naming in nameForm(naming) }
        }
        .font(TimerTheme.body())
        .foregroundStyle(TimerTheme.chalk)
        .tint(TimerTheme.orange)
    }

    private var footer: Text {
        guard let current else { return Text("Fix the setup to save it.") }
        return Text(verbatim: "\(String(localized: current.mode.title)) · \(current.summary())")
    }

    @ViewBuilder
    private func nameForm(_ naming: PresetNaming) -> some View {
        switch naming {
        case .new:
            PresetNameForm(title: "Save Preset",
                           initialName: current.map { "\(String(localized: $0.mode.title)) \($0.summary())" } ?? "",
                           problem: { library.presets.problem(naming: $0) },
                           save: { name in
                               if let current {
                                   _ = try? library.savePreset(name, current)
                               }
                           })
        case let .rename(id, name):
            PresetNameForm(title: "Rename Preset", initialName: name,
                           problem: { library.presets.problem(naming: $0, excluding: id) },
                           save: { try? library.renamePreset(id, to: $0) })
        }
    }
}

private enum PresetNaming: Hashable {
    case new
    case rename(UUID, String)
}

private struct PresetNameForm: View {
    typealias Check = (String) -> PresetNameError?

    let title: LocalizedStringKey
    let check: Check
    let save: (String) -> Void
    @State private var name: String
    @FocusState private var focused: Bool
    @Environment(\.dismiss) private var dismiss

    init(title: LocalizedStringKey, initialName: String, problem: @escaping Check, save: @escaping (String) -> Void) {
        self.title = title
        check = problem
        self.save = save
        _name = State(initialValue: String(initialName.prefix(WorkoutPreset.maximumNameLength)))
    }

    private var problem: PresetNameError? {
        check(name)
    }

    var body: some View {
        Form {
            Section {
                HStack(spacing: 8) {
                    TextField("Name", text: $name)
                        .font(TimerTheme.body(18))
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .focused($focused)
                        .onSubmit(submit)
                        .accessibilityIdentifier("preset.name")
                    if !name.isEmpty {
                        Button {
                            name = ""
                            focused = true
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(TimerTheme.secondary)
                                .frame(minWidth: 44, minHeight: 44)
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Clear name")
                        .accessibilityIdentifier("preset.clearName")
                    }
                }
            } footer: {
                Group {
                    if let problem {
                        Text(problem.message)
                    } else {
                        Text("Up to \(WorkoutPreset.maximumNameLength) characters.")
                    }
                }
                .font(TimerTheme.body(14))
                .foregroundStyle(problem == nil ? TimerTheme.secondary : TimerTheme.orange)
                .accessibilityIdentifier("preset.problem")
            }
            .listRowBackground(TimerTheme.surface)
        }
        .scrollContentBackground(.hidden)
        .background(TimerTheme.background.ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: submit)
                    .disabled(problem != nil)
                    .accessibilityIdentifier("preset.saveName")
            }
        }
        .onAppear { focused = true }
    }

    private func submit() {
        guard problem == nil else { return }
        save(name)
        dismiss()
    }
}

private struct PresetRow: View {
    let preset: WorkoutPreset
    let load: () -> Void
    let start: () -> Void
    let rename: () -> Void
    let delete: () -> Void

    var body: some View {
        // Side by side when the name and buttons fit; otherwise the buttons go under the name, so long names,
        // long translations and large text never squeeze the Start label.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) { details; actions }
            VStack(alignment: .leading, spacing: 12) { details; actions }
        }
        .swipeActions(edge: .trailing) {
            Button("Delete", systemImage: "trash", role: .destructive, action: delete)
                .accessibilityIdentifier("preset.swipeDelete")
            Button("Rename", systemImage: "pencil", action: rename)
                .tint(TimerTheme.blue)
                .accessibilityIdentifier("preset.swipeRename")
        }
    }

    private var details: some View {
        Button(action: load) {
            VStack(alignment: .leading, spacing: 2) {
                Text(preset.name).font(TimerTheme.body(18, strong: true))
                Text(verbatim: "\(String(localized: preset.configuration.mode.title)) · "
                    + preset.configuration.summary())
                    .font(TimerTheme.body(15))
                    .foregroundStyle(TimerTheme.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .foregroundStyle(TimerTheme.chalk)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Loads this preset into the setup.")
        .accessibilityIdentifier("preset.load.\(preset.name)")
    }

    private var actions: some View {
        HStack(spacing: 12) {
            Button(action: start) {
                // An explicit icon and title: a list Label reserves an icon column and wraps a short title.
                HStack(spacing: 8) {
                    Image(systemName: "play.fill")
                    Text("Start")
                }
                .font(TimerTheme.body(16, strong: true))
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(TimerTheme.orange, in: Capsule())
                .foregroundStyle(TimerTheme.background)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("Start \(preset.name)")
            .accessibilityIdentifier("preset.start.\(preset.name)")
            Menu {
                Button("Rename", systemImage: "pencil", action: rename)
                    .accessibilityIdentifier("preset.rename")
                Button("Delete", systemImage: "trash", role: .destructive, action: delete)
                    .accessibilityIdentifier("preset.delete")
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title2)
                    .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("More for \(preset.name)")
            .accessibilityIdentifier("preset.menu.\(preset.name)")
        }
        .fixedSize()
    }
}
