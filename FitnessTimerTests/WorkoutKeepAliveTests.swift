#if os(iOS)
@testable import FitnessTimer
import Foundation
import Testing
import UIKit

@MainActor
struct WorkoutKeepAliveTests {
    @Test func beginThenEndHoldsAndReleasesTheAudioAndEndsTheWorkoutSession() {
        let fixture = KeepAliveFixture()
        fixture.keepAlive.begin()
        #expect(fixture.keepAlive.isRunning)
        fixture.keepAlive.end()
        #expect(fixture.audio.calls == [.hold, .release])
        #expect(fixture.workout.ends == 1)
        #expect(!fixture.keepAlive.isRunning)
    }

    @Test func endingTwiceOrBeforeBeginningDoesNothing() {
        let fixture = KeepAliveFixture()
        fixture.keepAlive.end()
        #expect(fixture.audio.calls.isEmpty)
        fixture.keepAlive.begin()
        fixture.keepAlive.end()
        fixture.keepAlive.end()
        #expect(fixture.audio.calls == [.hold, .release])
        #expect(fixture.workout.ends == 1)
    }

    @Test func withoutAWorkoutSessionTheAudioStillHolds() {
        let fixture = KeepAliveFixture(startsWorkout: false)
        fixture.keepAlive.begin()
        #expect(fixture.keepAlive.isRunning)
        #expect(fixture.audio.calls == [.hold])
        fixture.keepAlive.end()
        #expect(fixture.audio.calls == [.hold, .release])
    }

    @Test func terminationReleasesTheAudioAndEndsTheWorkoutSession() {
        let fixture = KeepAliveFixture()
        fixture.keepAlive.begin()
        fixture.notifications.post(name: UIApplication.willTerminateNotification, object: nil)
        #expect(fixture.audio.calls == [.hold, .release])
        #expect(fixture.workout.ends == 1)
        #expect(!fixture.keepAlive.isRunning)
    }
}

@MainActor
private struct KeepAliveFixture {
    let audio = RecordingAudioHold()
    let workout = RecordingWorkoutSession()
    let notifications = NotificationCenter()
    let keepAlive: WorkoutKeepAlive

    init(startsWorkout: Bool = true) {
        let workout = workout
        let end: @MainActor () -> Void = { workout.ends += 1 }
        keepAlive = WorkoutKeepAlive(cues: audio, notifications: notifications,
                                     startWorkoutSession: { startsWorkout ? end : nil })
    }
}

@MainActor
private final class RecordingAudioHold: AudioHolding {
    enum Call { case hold, release }

    private(set) var calls: [Call] = []

    func hold() {
        calls.append(.hold)
    }

    func release() {
        calls.append(.release)
    }
}

@MainActor
private final class RecordingWorkoutSession {
    var ends = 0
}
#endif
