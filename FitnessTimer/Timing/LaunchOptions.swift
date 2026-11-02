/// The launch arguments that UI tests and screenshot runs pass, read once when the app starts.
/// A normal launch passes none of them, and an argument with a missing or invalid value is ignored.
nonisolated struct LaunchOptions: Equatable, Sendable {
    static let inMemoryStoreArgument = "-inMemoryWorkoutStore"
    static let clockScaleArgument = "-uiTestClockScale"
    static let frozenElapsedArgument = "-storeScreenshotElapsedSeconds"
    static let hapticHardwareArgument = "-assumeHapticHardware"
    static let skipBackgroundAccessArgument = "-skipBackgroundAccessPrompt"
    static let muteCueAudioArgument = "-muteCueAudio"
    static let clockScales = 2 ... 50

    /// Starts from an empty `InMemoryWorkoutStore`, so a test never reads or changes an earlier run's settings.
    var usesInMemoryStore = false
    /// Runs the timer this many times faster (`ScaledTimerClock`), so tests do not wait out real phases.
    var clockScale: Int?
    /// Freezes a running workout at this moment (`FrozenTimerClock`) for App Store screenshots.
    var frozenElapsed: Duration?
    /// Shows the phone's haptics control on a simulator, which has no haptic engine.
    var assumesHapticHardware = false
    /// Skips the Health access sheet and system prompt, which would cover the screen on a fresh simulator.
    var skipsBackgroundAccessPrompt = false
    /// Plays every cue at volume 0, so a test run is silent on the Mac's speakers while the audio path still runs.
    var mutesCueAudio = false

    init() {}

    init(arguments: [String]) {
        usesInMemoryStore = arguments.contains(Self.inMemoryStoreArgument)
        clockScale = Self.integer(after: Self.clockScaleArgument, in: arguments).flatMap {
            Self.clockScales.contains($0) ? $0 : nil
        }
        frozenElapsed = Self.integer(after: Self.frozenElapsedArgument, in: arguments).flatMap {
            $0 >= 0 ? .seconds($0) : nil
        }
        assumesHapticHardware = arguments.contains(Self.hapticHardwareArgument)
        skipsBackgroundAccessPrompt = arguments.contains(Self.skipBackgroundAccessArgument)
        mutesCueAudio = arguments.contains(Self.muteCueAudioArgument)
    }

    private static func integer(after name: String, in arguments: [String]) -> Int? {
        guard let index = arguments.firstIndex(of: name), arguments.indices.contains(index + 1) else { return nil }
        return Int(arguments[index + 1])
    }
}
