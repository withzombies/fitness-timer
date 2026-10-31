import Foundation

nonisolated enum PresetNameError: Error, Equatable, Sendable {
    case empty
    case tooLong
    case duplicate

    var message: LocalizedStringResource {
        switch self {
        case .empty: LocalizedStringResource("Enter a name.", bundle: .catalog, comment: "Preset name problem")
        case .tooLong:
            LocalizedStringResource("Use \(WorkoutPreset.maximumNameLength) characters or fewer.", bundle: .catalog,
                                    comment: "Preset name problem")
        case .duplicate:
            LocalizedStringResource("A preset with this name already exists.", bundle: .catalog,
                                    comment: "Preset name problem")
        }
    }
}

/// A named workout that the user saved from the setup screen.
nonisolated struct WorkoutPreset: Identifiable, Equatable, Codable, Sendable {
    static let maximumNameLength = 30

    let id: UUID
    let name: String
    let configuration: WorkoutConfiguration

    /// Trims the name and checks its length. Uniqueness is a property of the collection.
    static func validatedName(_ name: String) throws(PresetNameError) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw .empty }
        guard trimmed.count <= maximumNameLength else { throw .tooLong }
        return trimmed
    }

    private init(id: UUID, validName: String, configuration: WorkoutConfiguration) {
        self.id = id
        name = validName
        self.configuration = configuration
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, configuration
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(id: container.decode(UUID.self, forKey: .id),
                      validName: Self.validatedName(container.decode(String.self, forKey: .name)),
                      configuration: container.decode(WorkoutConfiguration.self, forKey: .configuration))
    }

    fileprivate static func make(id: UUID, name: String, configuration: WorkoutConfiguration) -> Self {
        Self(id: id, validName: name, configuration: configuration)
    }
}

/// The saved presets, sorted by name, with names that are unique without regard to case.
nonisolated struct WorkoutPresets: Equatable, Codable, Sendable {
    private(set) var all: [WorkoutPreset] = []

    init() {}

    /// Decodes each entry on its own so that one damaged entry does not discard the others.
    init(from decoder: any Decoder) throws {
        var container = try decoder.unkeyedContainer()
        var presets = WorkoutPresets()
        while !container.isAtEnd {
            guard let preset = try? container.decode(WorkoutPreset.self) else {
                _ = try? container.decode(SkippedEntry.self)
                continue
            }
            let isNew = !presets.all.contains { $0.id == preset.id }
            if isNew, (try? presets.availableName(preset.name, excluding: preset.id)) != nil {
                presets.insert(preset)
            }
        }
        self = presets
    }

    func encode(to encoder: any Encoder) throws {
        try all.encode(to: encoder)
    }

    func availableName(_ name: String, excluding id: UUID? = nil) throws(PresetNameError) -> String {
        let valid = try WorkoutPreset.validatedName(name)
        guard !all.contains(where: { $0.id != id && $0.name.caseInsensitiveCompare(valid) == .orderedSame }) else {
            throw .duplicate
        }
        return valid
    }

    /// Why `name` cannot be used, or nil when it can.
    func problem(naming name: String, excluding id: UUID? = nil) -> PresetNameError? {
        do {
            _ = try availableName(name, excluding: id)
            return nil
        } catch {
            return error
        }
    }

    @discardableResult
    mutating func add(name: String, configuration: WorkoutConfiguration) throws(PresetNameError) -> WorkoutPreset {
        let preset = try WorkoutPreset.make(id: UUID(), name: availableName(name), configuration: configuration)
        insert(preset)
        return preset
    }

    mutating func rename(id: UUID, to name: String) throws(PresetNameError) {
        let valid = try availableName(name, excluding: id)
        guard let preset = all.first(where: { $0.id == id }) else { return }
        delete(id: id)
        insert(.make(id: id, name: valid, configuration: preset.configuration))
    }

    mutating func delete(id: UUID) {
        all.removeAll { $0.id == id }
    }

    private mutating func insert(_ preset: WorkoutPreset) {
        let index = all.firstIndex { $0.name.localizedStandardCompare(preset.name) == .orderedDescending }
        all.insert(preset, at: index ?? all.endIndex)
    }
}

/// Consumes one undecodable array element so that decoding can continue with the next one.
private nonisolated struct SkippedEntry: Decodable {
    init(from _: any Decoder) {}
}
