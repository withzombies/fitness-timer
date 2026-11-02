@testable import FitnessTimer
import Foundation
import Testing

@MainActor
struct TimerSessionTests {
    @Test func restRepeatsManualWorkAndTimedRecovery() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .rest))
        fixture.clock.now = .seconds(3)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.phase == .work)
        fixture.clock.now = .seconds(23)
        fixture.session.startRest()
        #expect(fixture.session.snapshot.phase == .rest)
        #expect(fixture.session.snapshot.remainingSeconds == 90)
        fixture.session.startRest()
        fixture.clock.now = .seconds(150)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.phase == .work)
        #expect(fixture.session.snapshot.phaseElapsed == .seconds(37))
        #expect(fixture.session.status == .running)
    }

    @Test func restIgnoresStartRestDuringTheLeadIn() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .rest))
        fixture.session.startRest()
        #expect(fixture.session.snapshot.phase == .preparing)
    }

    @Test func restWorkHasNoCountdown() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .rest))
        fixture.clock.now = .seconds(3)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.phase == .work)
        #expect(fixture.session.snapshot.countdown == nil)
    }

    @Test func restIgnoresStartRestWhilePaused() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .rest))
        fixture.clock.now = .seconds(3)
        fixture.session.pause()
        fixture.session.startRest()
        #expect(fixture.session.snapshot.phase == .work)
        #expect(fixture.session.status == .paused)
    }

    @Test func restRecoveryCountsDownOnceAndThenSignalsWork() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .rest))
        fixture.clock.now = .seconds(3)
        fixture.session.startRest()
        fixture.clock.now = .seconds(90)
        fixture.session.refresh()
        #expect(fixture.audio.played.last == .countdown(3))
        fixture.session.refresh()
        #expect(fixture.audio.played.filter { $0 == .countdown(3) }.count == 2)
        for second in 91 ... 92 {
            fixture.clock.now = .seconds(second)
            fixture.session.refresh()
            #expect(fixture.audio.played.last == .countdown(93 - second))
        }
        fixture.clock.now = .seconds(93)
        fixture.session.refresh()
        #expect(fixture.audio.played.last == .transition)
        #expect(fixture.session.snapshot.phase == .work)
    }

    @Test func restRecoveryFinishedAwayReturnsSilently() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .rest))
        fixture.clock.now = .seconds(3)
        fixture.session.startRest()
        fixture.session.setForeground(false)
        let count = fixture.audio.played.count
        fixture.clock.now = .seconds(110)
        fixture.session.setForeground(true)
        #expect(fixture.session.snapshot.phase == .work)
        #expect(fixture.session.snapshot.phaseElapsed == .seconds(17))
        #expect(fixture.audio.played.count == count)
    }

    @Test func restIgnoresStartRestAfterReset() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .rest))
        fixture.clock.now = .seconds(3)
        fixture.session.reset()
        fixture.session.startRest()
        #expect(fixture.session.status == .ready)
        #expect(fixture.session.snapshot.phase == .ready)
    }

    @Test func startsPreparationAndKeepsForegroundScreenAwake() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .emom))
        #expect(fixture.session.status == .running)
        #expect(fixture.session.snapshot.remainingSeconds == 3)
        #expect(fixture.audio.played == [.countdown(3)])
        #expect(fixture.screen.isKeptAwake)
        fixture.session.reset()
        #expect(!fixture.screen.isKeptAwake)
        #expect(fixture.session.snapshot.phase == .ready)
    }

    @Test func pauseFreezesTimeAndResumeDoesNotAddPreparation() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .emom))
        fixture.clock.now = .seconds(2)
        fixture.session.pause()
        #expect(fixture.session.snapshot.remainingSeconds == 1)
        #expect(!fixture.screen.isKeptAwake)
        fixture.clock.now = .seconds(102)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.remainingSeconds == 1)
        fixture.session.resume()
        fixture.clock.now = .seconds(103)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.phase == .work)
        #expect(fixture.session.snapshot.remainingSeconds == 60)
    }

    @Test func repeatedCommandsDoNotRestartOrReplayCues() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .emom))
        fixture.clock.now = .seconds(1)
        fixture.session.start(.defaults(for: .rest))
        fixture.session.refresh()
        fixture.session.refresh()
        #expect(fixture.audio.played == [.countdown(3), .countdown(2)])
        #expect(fixture.session.configuration.mode == .emom)
        fixture.session.pause()
        fixture.session.pause()
        fixture.session.resume()
        fixture.session.resume()
        fixture.clock.now = .seconds(3)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.remainingSeconds == 60)
    }

    @Test func backgroundReconcilesWithoutReplayingMissedCues() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .emom))
        fixture.session.setForeground(false)
        #expect(!fixture.screen.isKeptAwake)
        fixture.clock.now = .seconds(190)
        fixture.session.setForeground(true)
        #expect(fixture.session.snapshot.round == 4)
        #expect(fixture.session.snapshot.remainingSeconds == 53)
        #expect(fixture.audio.played == [.countdown(3)])
        #expect(fixture.screen.isKeptAwake)
        fixture.clock.now = .seconds(240)
        fixture.session.refresh()
        #expect(fixture.audio.played.last == .countdown(3))
        #expect(fixture.audio.played.count == 2)
    }

    @Test func workoutCompletedInBackgroundReturnsSilently() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .amrap))
        fixture.session.setForeground(false)
        fixture.clock.now = .seconds(1000)
        fixture.session.setForeground(true)
        #expect(fixture.session.status == .completed)
        #expect(fixture.session.snapshot.remainingSeconds == 0)
        #expect(fixture.audio.played.count == 1)
        #expect(!fixture.screen.isKeptAwake)
    }

    @Test func mutingStopsAudioAndDoesNotReplayOnUnmute() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .emom))
        let stopsBefore = fixture.audio.stopCount
        fixture.session.isSoundEnabled = false
        #expect(fixture.audio.stopCount == stopsBefore + 1)
        fixture.clock.now = .seconds(1)
        fixture.session.refresh()
        fixture.session.isSoundEnabled = true
        fixture.session.refresh()
        #expect(fixture.audio.played.count == 1)
        fixture.clock.now = .seconds(2)
        fixture.session.refresh()
        #expect(fixture.audio.played.last == .countdown(1))
    }

    @Test func soundSettingIsStoredAndRestored() {
        let store = InMemoryWorkoutStore()
        let fixture = SessionFixture(store: store)
        #expect(fixture.session.isSoundEnabled)
        fixture.session.isSoundEnabled = false
        #expect(!store.isSoundEnabled)
        let relaunched = SessionFixture(store: store)
        #expect(!relaunched.session.isSoundEnabled)
        relaunched.session.start(.defaults(for: .emom))
        #expect(relaunched.audio.played.isEmpty)
    }

    @Test func resetCancelsOldSessionBeforeRestart() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .emom))
        fixture.session.reset()
        fixture.clock.now = .seconds(500)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.phase == .ready)
        fixture.session.start(.defaults(for: .rest))
        #expect(fixture.session.snapshot.phase == .preparing)
        #expect(fixture.session.snapshot.remainingSeconds == 3)
        fixture.clock.now = .seconds(503)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.remainingSeconds == nil)
    }

    @Test func amrapRoundsAreManualAndCannotBecomeNegative() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .amrap))
        fixture.clock.now = .seconds(3)
        fixture.session.refresh()
        fixture.session.addRound()
        fixture.session.addRound()
        fixture.session.removeRound()
        #expect(fixture.session.countedRounds == 1)
        fixture.session.removeRound()
        fixture.session.removeRound()
        #expect(fixture.session.countedRounds == 0)
        fixture.session.reset()
        fixture.session.addRound()
        #expect(fixture.session.countedRounds == 0)
    }

    @Test func foregroundCompletionStopsKeepingScreenAwake() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .amrap))
        fixture.clock.now = .seconds(603)
        fixture.session.refresh()
        #expect(fixture.session.status == .completed)
        #expect(fixture.audio.played.last == .completion)
        #expect(!fixture.screen.isKeptAwake)
        fixture.session.refresh()
        #expect(fixture.audio.played.filter { $0 == .completion }.count == 1)
    }

    /// Stage and tint read only the snapshot, so the status and the phase must agree on ready and completed.
    @Test func statusAndPhaseAgreeOnReadyAndCompleted() {
        let fixture = SessionFixture()
        func expectAgreement() {
            let session = fixture.session
            #expect((session.status == .ready) == (session.snapshot.phase == .ready))
            #expect((session.status == .completed) == (session.snapshot.phase == .completed))
        }
        expectAgreement()
        fixture.session.start(.defaults(for: .emom))
        expectAgreement()
        fixture.clock.now = .seconds(10)
        fixture.session.refresh()
        fixture.session.pause()
        expectAgreement()
        fixture.session.resume()
        fixture.clock.now = .seconds(604)
        fixture.session.refresh()
        #expect(fixture.session.status == .completed)
        expectAgreement()
        fixture.session.reset()
        expectAgreement()
    }
}
