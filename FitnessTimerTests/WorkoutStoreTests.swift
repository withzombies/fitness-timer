@testable import FitnessTimer
import Foundation
import Testing

@MainActor
struct WorkoutStoreTests {
    @Test func emptyStoreUsesDefaults() {
        let store = InMemoryWorkoutStore()
        #expect(store.isSoundEnabled)
        #expect(store.isHapticsEnabled)
        #expect(store.selectedMode == nil)
        #expect(store.presets.all.isEmpty)
        for mode in WorkoutMode.allCases {
            #expect(store.configuration(for: mode) == .defaults(for: mode))
        }
    }

    @Test func storesEachModeSeparately() throws {
        let store = InMemoryWorkoutStore()
        let emom = try WorkoutConfiguration(mode: .emom, workSeconds: 45, rounds: 8)
        let rest = try WorkoutConfiguration(mode: .rest, workSeconds: 0, restSeconds: 120)
        store.save(emom)
        store.save(rest)
        store.selectedMode = .rest
        store.isSoundEnabled = false
        #expect(store.configuration(for: .emom) == emom)
        #expect(store.configuration(for: .rest) == rest)
        #expect(store.configuration(for: .amrap) == .defaults(for: .amrap))
        #expect(store.selectedMode == .rest)
        #expect(!store.isSoundEnabled)
        store.selectedMode = nil
        #expect(store.selectedMode == nil)
    }

    @Test func corruptValuesFallBackToDefaults() {
        let store = InMemoryWorkoutStore()
        let keys: [WorkoutStoreKey] = [.selectedMode, .soundEnabled, .hapticsEnabled, .presets]
            + WorkoutMode.allCases.map(WorkoutStoreKey.configuration)
        for key in keys {
            store.set(Data("not json".utf8), forKey: key)
        }
        store.set(Data(#"{"mode":"emom","workSeconds":1,"restSeconds":0,"rounds":10}"#.utf8),
                  forKey: .configuration(.emom))
        store.set(Data(#"{"mode":"amrap","workSeconds":600,"restSeconds":0,"rounds":1}"#.utf8),
                  forKey: .configuration(.intervals))
        #expect(store.configuration(for: .emom) == .defaults(for: .emom))
        #expect(store.configuration(for: .intervals) == .defaults(for: .intervals))
        #expect(store.selectedMode == nil)
        #expect(store.isSoundEnabled)
        #expect(store.isHapticsEnabled)
        #expect(store.presets.all.isEmpty)
    }

    @Test func userDefaultsStoreSurvivesANewInstance() throws {
        let suite = "dev.aquilon.fitnesstimer.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = UserDefaultsWorkoutStore(defaults: defaults)
        var presets = WorkoutPresets()
        try presets.add(name: "Tabata", configuration: .defaults(for: .intervals))
        let amrap = try WorkoutConfiguration(mode: .amrap, workSeconds: 1200)
        store.save(amrap)
        store.selectedMode = .amrap
        store.isSoundEnabled = false
        store.isHapticsEnabled = false
        store.presets = presets

        let reopened = try UserDefaultsWorkoutStore(defaults: #require(UserDefaults(suiteName: suite)))
        #expect(reopened.configuration(for: .amrap) == amrap)
        #expect(reopened.selectedMode == .amrap)
        #expect(!reopened.isSoundEnabled)
        #expect(!reopened.isHapticsEnabled)
        #expect(reopened.presets == presets)
    }
}

@MainActor
struct WorkoutLibraryTests {
    @Test func remembersValidConfigurationsAndSelection() throws {
        let store = InMemoryWorkoutStore()
        let library = WorkoutLibrary(store: store)
        let intervals = try WorkoutConfiguration(mode: .intervals, workSeconds: 40, restSeconds: 20, rounds: 8)
        library.remember(intervals)
        library.select(.intervals)
        let reopened = WorkoutLibrary(store: store)
        #expect(reopened.selectedMode == .intervals)
        #expect(reopened.configuration(for: .intervals) == intervals)
        #expect(reopened.configuration(for: .emom) == .defaults(for: .emom))

        reopened.select(nil)
        #expect(WorkoutLibrary(store: store).selectedMode == nil)
    }

    @Test func presetChangesArePersisted() throws {
        let store = InMemoryWorkoutStore()
        let library = WorkoutLibrary(store: store)
        try library.savePreset("Tabata", .defaults(for: .intervals))
        let tabata = try #require(library.presets.all.first { $0.name == "Tabata" })
        try library.savePreset("Rest", .defaults(for: .rest))
        #expect(throws: PresetNameError.duplicate) {
            try library.savePreset("tabata", .defaults(for: .emom))
        }
        try library.renamePreset(tabata.id, to: "Tabata 20/10")
        #expect(WorkoutLibrary(store: store).presets.all.map(\.name) == ["Rest", "Tabata 20/10"])
        #expect(throws: PresetNameError.duplicate) {
            try library.renamePreset(tabata.id, to: "rest")
        }
        #expect(WorkoutLibrary(store: store).presets.all.map(\.name) == ["Rest", "Tabata 20/10"])
        library.deletePreset(tabata.id)
        #expect(WorkoutLibrary(store: store).presets.all.map(\.name) == ["Rest"])
    }
}
