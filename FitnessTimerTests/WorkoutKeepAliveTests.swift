#if os(iOS)
@testable import FitnessTimer
import Foundation
import Testing
import UIKit

@MainActor
struct WorkoutKeepAliveTests {
    @Test func beginThenEndHoldsAndReleasesTheAudioAndEndsTheWorkoutSession() async {
        let fixture = KeepAliveFixture()
        fixture.keepAlive.begin()
        await fixture.workout.waitForStart()
        #expect(fixture.keepAlive.isRunning)
        fixture.keepAlive.end()
        #expect(fixture.audio.calls == [.hold, .release])
        await fixture.workout.waitForEnd()
        #expect(fixture.workout.ends == 1)
        #expect(!fixture.keepAlive.isRunning)
    }

    @Test func endingTwiceOrBeforeBeginningDoesNothing() async {
        let fixture = KeepAliveFixture()
        fixture.keepAlive.end()
        #expect(fixture.audio.calls.isEmpty)
        fixture.keepAlive.begin()
        await fixture.workout.waitForStart()
        fixture.keepAlive.end()
        fixture.keepAlive.end()
        #expect(fixture.audio.calls == [.hold, .release])
        await fixture.workout.waitForEnd()
        #expect(fixture.workout.ends == 1)
    }

    @Test func withoutAWorkoutSessionTheAudioStillHolds() async {
        let fixture = KeepAliveFixture(startsWorkout: false)
        fixture.keepAlive.begin()
        await fixture.workout.waitForStart()
        #expect(fixture.keepAlive.isRunning)
        #expect(fixture.audio.calls == [.hold])
        fixture.keepAlive.end()
        #expect(fixture.audio.calls == [.hold, .release])
    }

    @Test func terminationReleasesTheAudioAndEndsTheWorkoutSession() async {
        let fixture = KeepAliveFixture()
        fixture.keepAlive.begin()
        await fixture.workout.waitForStart()
        fixture.notifications.post(name: UIApplication.willTerminateNotification, object: nil)
        #expect(fixture.audio.calls == [.hold, .release])
        await fixture.workout.waitForEnd()
        #expect(fixture.workout.ends == 1)
        #expect(!fixture.keepAlive.isRunning)
    }

    @Test func resetDuringPendingStartupReleasesAudioAndEndsTheLateSession() async {
        let fixture = KeepAliveFixture()
        fixture.workout.suspendStart = true
        fixture.keepAlive.begin()
        await fixture.workout.waitForStart()
        fixture.keepAlive.end()
        #expect(!fixture.keepAlive.isRunning)
        #expect(fixture.audio.calls == [.hold, .release])
        #expect(fixture.workout.ends == 0)
        fixture.workout.finishStart()
        await fixture.workout.waitForEnd()
        #expect(fixture.workout.ends == 1)
    }

    @Test func restartingWaitsForThePreviousPendingSessionToEnd() async {
        let fixture = KeepAliveFixture()
        fixture.workout.suspendStart = true
        fixture.keepAlive.begin()
        await fixture.workout.waitForStart()
        fixture.keepAlive.end()
        fixture.keepAlive.begin()
        #expect(fixture.workout.starts == 1)
        fixture.workout.suspendStart = false
        fixture.workout.finishStart()
        await fixture.workout.waitForSecondStart()
        #expect(fixture.workout.events == ["start", "end", "start"])
        // The previous session is released before the new startup can proceed.
        #expect(fixture.workout.ends == 1)
        fixture.keepAlive.end()
        await fixture.workout.waitForEnd(count: 2)
        #expect(fixture.workout.ends == 2)
    }

    @Test func restartingWaitsForAnEstablishedSessionToFinishEnding() async {
        let fixture = KeepAliveFixture()
        fixture.workout.suspendEnd = true
        fixture.keepAlive.begin()
        await fixture.workout.waitForStart()
        fixture.keepAlive.end()
        await fixture.workout.waitForEndStart()
        fixture.keepAlive.begin()
        #expect(fixture.workout.starts == 1)
        #expect(fixture.workout.ends == 0)
        fixture.workout.suspendEnd = false
        fixture.workout.finishEnd()
        await fixture.workout.waitForSecondStart()
        #expect(fixture.workout.events == ["start", "end", "start"])
        fixture.keepAlive.end()
        await fixture.workout.waitForEnd(count: 2)
        #expect(fixture.workout.ends == 2)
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
        let end: @Sendable () async -> Void = { await workout.end() }
        keepAlive = WorkoutKeepAlive(cues: audio, notifications: notifications,
                                     startWorkoutSession: {
                                         await workout.start()
                                         return startsWorkout ? end : nil
                                     })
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
    var starts = 0
    var events: [String] = []
    private var secondStartWaiter: CheckedContinuation<Void, Never>?
    var suspendStart = false
    var suspendEnd = false
    private var endStarted = false
    private var endStartWaiter: CheckedContinuation<Void, Never>?
    private var endContinuation: CheckedContinuation<Void, Never>?
    private var expectedEnds = 1
    private var startContinuation: CheckedContinuation<Void, Never>?
    private var startWaiter: CheckedContinuation<Void, Never>?
    private var endWaiter: CheckedContinuation<Void, Never>?

    func start() async {
        starts += 1
        events.append("start")
        if starts == 2 {
            secondStartWaiter?.resume()
            secondStartWaiter = nil
        }
        startWaiter?.resume()
        startWaiter = nil
        if suspendStart {
            await withCheckedContinuation { startContinuation = $0 }
        }
    }

    func finishStart() {
        startContinuation?.resume()
        startContinuation = nil
    }

    func end() async {
        endStarted = true
        endStartWaiter?.resume()
        endStartWaiter = nil
        if suspendEnd {
            await withCheckedContinuation { endContinuation = $0 }
        }
        ends += 1
        events.append("end")
        if ends == expectedEnds {
            endWaiter?.resume()
            endWaiter = nil
        }
    }

    func waitForStart() async {
        guard starts == 0 else { return }
        await withCheckedContinuation { startWaiter = $0 }
    }

    func waitForSecondStart() async {
        guard starts < 2 else { return }
        await withCheckedContinuation { secondStartWaiter = $0 }
    }

    func finishEnd() {
        endContinuation?.resume()
        endContinuation = nil
    }

    func waitForEndStart() async {
        guard !endStarted else { return }
        await withCheckedContinuation { endStartWaiter = $0 }
    }

    func waitForEnd(count: Int = 1) async {
        guard ends < count else { return }
        expectedEnds = count
        await withCheckedContinuation { endWaiter = $0 }
    }
}
#endif
