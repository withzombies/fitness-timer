@testable import FitnessTimer
import Foundation

@MainActor
struct SessionFixture {
    let clock = ManualTimerClock()
    let audio = RecordingCuePlayer()
    let haptics = RecordingHapticPlayer()
    let screen = RecordingScreenController()
    let activity = RecordingWorkoutActivity()
    let background = RecordingBackgroundRunner()
    let session: TimerSession

    init(store: any WorkoutStore = InMemoryWorkoutStore()) {
        session = TimerSession(clock: clock, cues: audio, haptics: haptics, screen: screen, store: store,
                               activity: activity, background: background)
    }
}

/// Grants background running only when a test sets `grants`, so other tests see today's foreground-only session.
@MainActor
final class RecordingBackgroundRunner: BackgroundRunning {
    var grants = false
    private(set) var isRunning = false
    private(set) var began: [BackgroundRunStatus] = []
    private(set) var updates: [BackgroundRunStatus] = []
    private(set) var endCount = 0
    private var onEnd: (@MainActor () -> Void)?

    func begin(_ status: BackgroundRunStatus, onEnd: @escaping @MainActor () -> Void) {
        began.append(status)
        isRunning = grants
        self.onEnd = onEnd
    }

    func update(_ status: BackgroundRunStatus) {
        updates.append(status)
    }

    func end() {
        endCount += 1
        isRunning = false
        onEnd = nil
    }

    /// The system or the person stopped the run.
    func expire() {
        isRunning = false
        onEnd?()
        onEnd = nil
    }
}

@MainActor
final class ManualTimerClock: TimerClock {
    var now: Duration = .zero

    func waitForNextUpdate() async throws {
        try await Task.sleep(for: .seconds(3600))
    }
}

@MainActor
final class RecordingCuePlayer: CuePlaying {
    var played: [TimerCue] = []
    var stopCount = 0
    var shouldFail = false

    func play(_ cue: TimerCue) throws {
        if shouldFail {
            throw CocoaError(.fileReadCorruptFile)
        }
        played.append(cue)
    }

    func stop() {
        stopCount += 1
    }
}

@MainActor
final class RecordingScreenController: ScreenAwakeControlling {
    var isKeptAwake = false

    func setKeepAwake(_ enabled: Bool) {
        isKeptAwake = enabled
    }
}

@MainActor
final class RecordingHapticPlayer: HapticPlaying {
    enum Event: Equatable {
        case prepare
        case play(HapticFeedback)
    }

    var isAvailable = true
    private(set) var events: [Event] = []

    var played: [HapticFeedback] {
        events.compactMap {
            if case let .play(feedback) = $0 {
                feedback
            } else {
                nil
            }
        }
    }

    func prepare() {
        events.append(.prepare)
    }

    func play(_ feedback: HapticFeedback) {
        events.append(.play(feedback))
    }
}

@MainActor
final class RecordingWorkoutActivity: WorkoutActivityControlling {
    enum Event: Equatable {
        case show(phase: TimerPhase, elapsed: Duration, isPaused: Bool)
        case finish(elapsed: Duration)
        case remove
    }

    private(set) var events: [Event] = []

    func show(_ progress: WorkoutProgress) {
        let engine = TimerEngine(configuration: progress.configuration, restStartedAt: progress.restStartedAt)
        events.append(.show(phase: engine.snapshot(at: progress.elapsed).phase, elapsed: progress.elapsed,
                            isPaused: progress.isPaused))
    }

    func finish(_ progress: WorkoutProgress) {
        events.append(.finish(elapsed: progress.elapsed))
    }

    func remove() {
        events.append(.remove)
    }
}
