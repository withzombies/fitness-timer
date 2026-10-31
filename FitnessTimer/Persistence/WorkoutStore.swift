import Foundation

/// The values that FIT TMR keeps between launches. A running session is never stored.
enum WorkoutStoreKey: Hashable, Sendable {
    case selectedMode
    case soundEnabled
    case hapticsEnabled
    case configuration(WorkoutMode)
    case presets

    static var allCases: [Self] {
        [.selectedMode, .soundEnabled, .hapticsEnabled, .presets] + WorkoutMode.allCases.map(configuration)
    }

    var name: String {
        switch self {
        case .selectedMode: "workout.selectedMode"
        case .soundEnabled: "workout.soundEnabled"
        case .hapticsEnabled: "workout.hapticsEnabled"
        case let .configuration(mode): "workout.configuration.\(mode.rawValue)"
        case .presets: "workout.presets"
        }
    }
}

/// Reads and writes JSON values. Values that do not decode fall back to the built-in defaults.
@MainActor
protocol WorkoutStore: AnyObject {
    func data(forKey key: WorkoutStoreKey) -> Data?
    func set(_ data: Data?, forKey key: WorkoutStoreKey)
}

extension WorkoutStore {
    var isSoundEnabled: Bool {
        get { value(Bool.self, forKey: .soundEnabled) ?? true }
        set { setValue(newValue, forKey: .soundEnabled) }
    }

    var isHapticsEnabled: Bool {
        get { value(Bool.self, forKey: .hapticsEnabled) ?? true }
        set { setValue(newValue, forKey: .hapticsEnabled) }
    }

    var selectedMode: WorkoutMode? {
        get { value(WorkoutMode.self, forKey: .selectedMode) }
        set { setValue(newValue, forKey: .selectedMode) }
    }

    var presets: WorkoutPresets {
        get { value(WorkoutPresets.self, forKey: .presets) ?? WorkoutPresets() }
        set { setValue(newValue, forKey: .presets) }
    }

    func configuration(for mode: WorkoutMode) -> WorkoutConfiguration {
        guard
            let stored = value(WorkoutConfiguration.self, forKey: .configuration(mode)),
            stored.mode == mode else { return .defaults(for: mode) }
        return stored
    }

    func save(_ configuration: WorkoutConfiguration) {
        setValue(configuration, forKey: .configuration(configuration.mode))
    }

    private func value<Value: Decodable>(_: Value.Type, forKey key: WorkoutStoreKey) -> Value? {
        data(forKey: key).flatMap { try? JSONDecoder().decode(Value.self, from: $0) }
    }

    private func setValue(_ value: (some Encodable)?, forKey key: WorkoutStoreKey) {
        set(value.flatMap { try? JSONEncoder().encode($0) }, forKey: key)
    }
}

/// The production store. Pass an App Group suite instead of `.standard` when an extension needs the data.
@MainActor
final class UserDefaultsWorkoutStore: WorkoutStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func data(forKey key: WorkoutStoreKey) -> Data? {
        defaults.data(forKey: key.name)
    }

    func set(_ data: Data?, forKey key: WorkoutStoreKey) {
        defaults.set(data, forKey: key.name)
    }
}

/// Starts empty and forgets everything when the process ends. UI tests select it so they never read
/// or change the settings of an earlier run.
@MainActor
final class InMemoryWorkoutStore: WorkoutStore {
    static let launchArgument = "-inMemoryWorkoutStore"

    private var values: [WorkoutStoreKey: Data] = [:]

    func data(forKey key: WorkoutStoreKey) -> Data? {
        values[key]
    }

    func set(_ data: Data?, forKey key: WorkoutStoreKey) {
        values[key] = data
    }
}

@MainActor
func makeWorkoutStore(arguments: [String]) -> any WorkoutStore {
    arguments.contains(InMemoryWorkoutStore.launchArgument) ? InMemoryWorkoutStore() : UserDefaultsWorkoutStore()
}
