@testable import FitnessTimer
import Foundation

@MainActor
struct SessionFixture {
    let clock = ManualTimerClock()
    let audio = RecordingCuePlayer()
    let haptics = RecordingHapticPlayer()
    let screen = RecordingScreenController()
    let session: TimerSession

    init(store: any WorkoutStore = InMemoryWorkoutStore()) {
        session = TimerSession(clock: clock, cues: audio, haptics: haptics, screen: screen, store: store)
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
