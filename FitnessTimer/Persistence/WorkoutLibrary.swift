import Foundation
import Observation

/// The selected mode, each mode's last valid configuration and the named presets, kept in a `WorkoutStore`.
@MainActor
@Observable
final class WorkoutLibrary {
    private(set) var selectedMode: WorkoutMode?
    private(set) var presets: WorkoutPresets
    @ObservationIgnored private let store: any WorkoutStore

    init(store: any WorkoutStore) {
        self.store = store
        selectedMode = store.selectedMode
        presets = store.presets
    }

    func select(_ mode: WorkoutMode?) {
        selectedMode = mode
        store.selectedMode = mode
    }

    func configuration(for mode: WorkoutMode) -> WorkoutConfiguration {
        store.configuration(for: mode)
    }

    func remember(_ configuration: WorkoutConfiguration) {
        store.save(configuration)
    }

    @discardableResult
    func savePreset(_ name: String, _ configuration: WorkoutConfiguration) throws(PresetNameError) -> WorkoutPreset {
        let preset = try presets.add(name: name, configuration: configuration)
        store.presets = presets
        return preset
    }

    func renamePreset(_ id: UUID, to name: String) throws(PresetNameError) {
        try presets.rename(id: id, to: name)
        store.presets = presets
    }

    func deletePreset(_ id: UUID) {
        presets.delete(id: id)
        store.presets = presets
    }
}
