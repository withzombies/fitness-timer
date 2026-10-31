@testable import FitnessTimer
import Foundation
import Testing

struct WorkoutPresetTests {
    @Test func addingTrimsTheNameAndSortsByName() throws {
        var presets = WorkoutPresets()
        try presets.add(name: "  Tabata ", configuration: .defaults(for: .intervals))
        try presets.add(name: "Benchmark", configuration: .defaults(for: .amrap))
        #expect(presets.all.map(\.name) == ["Benchmark", "Tabata"])
        #expect(presets.all.map(\.configuration.mode) == [.amrap, .intervals])
    }

    @Test(arguments: ["", "   ", String(repeating: "x", count: WorkoutPreset.maximumNameLength + 1)])
    func rejectsEmptyAndLongNames(name: String) {
        var presets = WorkoutPresets()
        #expect(throws: PresetNameError.self) {
            try presets.add(name: name, configuration: .defaults(for: .emom))
        }
        #expect(presets.all.isEmpty)
    }

    @Test func acceptsANameAtTheLengthLimit() throws {
        var presets = WorkoutPresets()
        let name = String(repeating: "x", count: WorkoutPreset.maximumNameLength)
        try presets.add(name: name, configuration: .defaults(for: .emom))
        #expect(presets.all.first?.name == name)
    }

    @Test func rejectsDuplicateNamesWithoutRegardToCase() throws {
        var presets = WorkoutPresets()
        try presets.add(name: "Tabata", configuration: .defaults(for: .intervals))
        #expect(throws: PresetNameError.duplicate) {
            try presets.add(name: "tabata ", configuration: .defaults(for: .emom))
        }
        #expect(presets.all.count == 1)
    }

    @Test func renameValidatesAndAllowsTheSameName() throws {
        var presets = WorkoutPresets()
        let tabata = try presets.add(name: "Tabata", configuration: .defaults(for: .intervals))
        let other = try presets.add(name: "Other", configuration: .defaults(for: .emom))
        try presets.rename(id: tabata.id, to: "TABATA")
        #expect(presets.all.map(\.name) == ["Other", "TABATA"])
        #expect(throws: PresetNameError.duplicate) { try presets.rename(id: other.id, to: "tabata") }
        #expect(throws: PresetNameError.empty) { try presets.rename(id: other.id, to: " ") }
        try presets.rename(id: other.id, to: "Zebra")
        #expect(presets.all.map(\.name) == ["TABATA", "Zebra"])
        #expect(presets.all.last?.id == other.id)
        #expect(presets.all.last?.configuration == .defaults(for: .emom))
    }

    @Test func problemExplainsWhyANameCannotBeUsed() throws {
        var presets = WorkoutPresets()
        let tabata = try presets.add(name: "Tabata", configuration: .defaults(for: .intervals))
        #expect(presets.problem(naming: "TABATA") == .duplicate)
        #expect(presets.problem(naming: "TABATA", excluding: tabata.id) == nil)
        #expect(presets.problem(naming: "") == .empty)
        #expect(presets.problem(naming: "New") == nil)
    }

    @Test func deleteRemovesOnlyThatPreset() throws {
        var presets = WorkoutPresets()
        let first = try presets.add(name: "A", configuration: .defaults(for: .emom))
        try presets.add(name: "B", configuration: .defaults(for: .rest))
        presets.delete(id: first.id)
        #expect(presets.all.map(\.name) == ["B"])
    }

    @Test func encodingThenDecodingKeepsThePresets() throws {
        var presets = WorkoutPresets()
        try presets.add(name: "Tabata", configuration: .defaults(for: .intervals))
        try presets.add(name: "Rest", configuration: .defaults(for: .rest))
        let data = try JSONEncoder().encode(presets)
        #expect(try JSONDecoder().decode(WorkoutPresets.self, from: data) == presets)
    }

    @Test func decodingDropsInvalidEntriesAndKeepsTheRest() throws {
        let id = UUID()
        let last = UUID()
        let json = """
        [
          {"id":"\(id.uuidString)","name":"Good",
           "configuration":{"mode":"emom","workSeconds":60,"restSeconds":0,"rounds":10}},
          {"id":"\(UUID().uuidString)","name":"Bad range",
           "configuration":{"mode":"emom","workSeconds":1,"restSeconds":0,"rounds":10}},
          {"id":"\(UUID().uuidString)","name":"",
           "configuration":{"mode":"emom","workSeconds":60,"restSeconds":0,"rounds":10}},
          {"name":"No id"},
          42,
          {"id":"\(UUID().uuidString)","name":"good",
           "configuration":{"mode":"amrap","workSeconds":600,"restSeconds":0,"rounds":1}},
          {"id":"\(last.uuidString)","name":"Last",
           "configuration":{"mode":"rest","workSeconds":0,"restSeconds":90,"rounds":1}}
        ]
        """
        let presets = try JSONDecoder().decode(WorkoutPresets.self, from: Data(json.utf8))
        #expect(presets.all.map(\.id) == [id, last])
        #expect(presets.all.first?.configuration == .defaults(for: .emom))
    }
}
