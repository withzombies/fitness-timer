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
        fixture.session.reset()
    }

    @Test func restCuesPauseAndInvalidActions() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .rest))
        fixture.session.startRest()
        #expect(fixture.session.snapshot.phase == .preparing)
        fixture.clock.now = .seconds(3)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.countdown == nil)
        fixture.session.pause()
        fixture.session.startRest()
        #expect(fixture.session.snapshot.phase == .work)
        fixture.clock.now = .seconds(103)
        fixture.session.resume()
        fixture.session.startRest()
        fixture.clock.now = .seconds(190)
        fixture.session.refresh()
        #expect(fixture.audio.played.last == .countdown(3))
        fixture.session.refresh()
        #expect(fixture.audio.played.filter { $0 == .countdown(3) }.count == 2)
        for second in 191 ... 192 {
            fixture.clock.now = .seconds(second)
            fixture.session.refresh()
            #expect(fixture.audio.played.last == .countdown(193 - second))
        }
        fixture.clock.now = .seconds(193)
        fixture.session.refresh()
        #expect(fixture.audio.played.last == .transition)
        fixture.session.startRest()
        fixture.session.setForeground(false)
        let count = fixture.audio.played.count
        fixture.clock.now = .seconds(300)
        fixture.session.setForeground(true)
        #expect(fixture.session.snapshot.phaseElapsed == .seconds(17))
        #expect(fixture.audio.played.count == count)
        fixture.session.reset()
        fixture.session.startRest()
        #expect(fixture.session.status == .ready)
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
        fixture.session.reset()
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
        fixture.session.reset()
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
        fixture.session.reset()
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
        fixture.session.isSoundEnabled = false
        #expect(fixture.audio.stopCount > 0)
        fixture.clock.now = .seconds(1)
        fixture.session.refresh()
        fixture.session.isSoundEnabled = true
        fixture.session.refresh()
        #expect(fixture.audio.played.count == 1)
        fixture.clock.now = .seconds(2)
        fixture.session.refresh()
        #expect(fixture.audio.played.last == .countdown(1))
        fixture.session.reset()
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
        fixture.session.reset()
    }

    @Test func audioFailurePreservesVisualTiming() {
        let fixture = SessionFixture()
        fixture.audio.shouldFail = true
        fixture.session.start(.defaults(for: .rest))
        #expect(fixture.session.audioError != nil)
        fixture.clock.now = .seconds(3)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.phase == .work)
        #expect(fixture.session.snapshot.remainingSeconds == nil)
        fixture.session.reset()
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
}

@MainActor
private struct SessionFixture {
    let clock = ManualTimerClock()
    let audio = RecordingCuePlayer()
    let screen = RecordingScreenController()
    let session: TimerSession

    init() {
        session = TimerSession(clock: clock, cues: audio, screen: screen)
    }
}

@MainActor
private final class ManualTimerClock: TimerClock {
    var now: Duration = .zero

    func waitForNextUpdate() async throws {
        try await Task.sleep(for: .seconds(3600))
    }
}

@MainActor
private final class RecordingCuePlayer: CuePlaying {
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
private final class RecordingScreenController: ScreenAwakeControlling {
    var isKeptAwake = false

    func setKeepAwake(_ enabled: Bool) {
        isKeptAwake = enabled
    }
}
