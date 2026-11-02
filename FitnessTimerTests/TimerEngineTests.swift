@testable import FitnessTimer
import Testing

struct TimerEngineTests {
    @Test func preparationIsSeparateFromWorkoutTime() {
        let engine = TimerEngine(configuration: .defaults(for: .emom))
        #expect(engine.snapshot(at: .zero).phase == .preparing)
        #expect(engine.snapshot(at: .zero).remainingSeconds == 3)
        #expect(engine.snapshot(at: .seconds(1)).remainingSeconds == 2)
        #expect(engine.snapshot(at: .seconds(2)).remainingSeconds == 1)
        #expect(engine.snapshot(at: .seconds(3)).phase == .work)
        #expect(engine.snapshot(at: .seconds(3)).remainingSeconds == 60)
        #expect(engine.snapshot(at: .seconds(603)).phase == .completed)
    }

    @Test func emomTransitionsOnScheduleWithoutExtraPreparation() {
        let engine = TimerEngine(configuration: .defaults(for: .emom))
        #expect(engine.snapshot(at: .seconds(60)).countdown == 3)
        #expect(engine.snapshot(at: .seconds(63)).round == 2)
        #expect(engine.snapshot(at: .seconds(63)).remainingSeconds == 60)
        #expect(engine.snapshot(at: .milliseconds(63500)).remainingSeconds == 60)
        #expect(engine.snapshot(at: .seconds(64)).remainingSeconds == 59)
    }

    @Test func workRestHasCorrectRoundsAndNoFinalRest() throws {
        let configuration = try WorkoutConfiguration(mode: .intervals, workSeconds: 5, restSeconds: 5, rounds: 2)
        let engine = TimerEngine(configuration: configuration)
        #expect(engine.snapshot(at: .seconds(7)).phase == .work)
        #expect(engine.snapshot(at: .seconds(8)).phase == .rest)
        #expect(engine.snapshot(at: .seconds(8)).remainingSeconds == 5)
        #expect(engine.snapshot(at: .seconds(13)).phase == .work)
        #expect(engine.snapshot(at: .seconds(13)).round == 2)
        #expect(engine.snapshot(at: .seconds(17)).phase == .work)
        #expect(engine.snapshot(at: .seconds(18)).phase == .completed)
    }

    @Test func amrapFinishesAtZero() throws {
        let engine = try TimerEngine(configuration: WorkoutConfiguration(mode: .amrap, workSeconds: 5))
        #expect(engine.snapshot(at: .seconds(7)).remainingSeconds == 1)
        #expect(engine.snapshot(at: .seconds(8)).phase == .completed)
        #expect(engine.snapshot(at: .seconds(100)).remainingSeconds == 0)
    }

    @Test func snapshotCarriesThePhaseLength() {
        let emom = TimerEngine(configuration: .defaults(for: .emom))
        let intervals = TimerEngine(configuration: .defaults(for: .intervals))
        let rest = TimerEngine(configuration: .defaults(for: .rest))
        let recovering = TimerEngine(configuration: .defaults(for: .rest), restStartedAt: .seconds(10))
        #expect(emom.snapshot(at: .zero).phaseLength == .seconds(3))
        #expect(emom.snapshot(at: .seconds(3)).phaseLength == .seconds(60))
        #expect(intervals.snapshot(at: .seconds(33)).phase == .rest)
        #expect(intervals.snapshot(at: .seconds(33)).phaseLength == .seconds(30))
        #expect(rest.snapshot(at: .seconds(5)).phaseLength == nil)
        #expect(recovering.snapshot(at: .seconds(20)).phaseLength == .seconds(90))
        #expect(emom.snapshot(at: .seconds(603)).phaseLength == nil)
        #expect(TimerSnapshot.ready(configuration: .defaults(for: .emom)).phaseLength == nil)
    }

    @Test func restModeStartsWithUnlimitedWork() {
        let engine = TimerEngine(configuration: .defaults(for: .rest))
        #expect(engine.snapshot(at: .seconds(3)).phase == .work)
    }

    @Test func countdownAndTransitionsEmitOnce() {
        let engine = TimerEngine(configuration: .defaults(for: .emom))
        #expect(engine.cue(from: nil, to: .zero) == .countdown(3))
        #expect(engine.cue(from: .zero, to: .milliseconds(500)) == nil)
        #expect(engine.cue(from: .milliseconds(500), to: .seconds(1)) == .countdown(2))
        #expect(engine.cue(from: .seconds(2), to: .seconds(3)) == .transition)
        #expect(engine.cue(from: .seconds(59), to: .seconds(60)) == .countdown(3))
        #expect(engine.cue(from: .seconds(62), to: .seconds(63)) == .transition)
        #expect(engine.cue(from: .seconds(602), to: .seconds(603)) == .completion)
        #expect(engine.cue(from: .seconds(603), to: .seconds(604)) == nil)
    }

    @Test(arguments: [3, 2, 1])
    func emomCountsDownEachSecondBeforeNextRound(seconds: Int) throws {
        let engine = try TimerEngine(configuration: WorkoutConfiguration(mode: .emom, workSeconds: 60, rounds: 2))
        let elapsed = Duration.seconds(63 - seconds)
        #expect(engine.cue(from: elapsed - .seconds(1), to: elapsed) == .countdown(seconds))
        #expect(engine.snapshot(at: .seconds(63)).round == 2)
        #expect(engine.cue(from: .seconds(62), to: .seconds(63)) == .transition)
    }

    @Test(arguments: [8, 13])
    func intervalsCountDownBeforeWorkAndRest(boundary: Int) throws {
        let configuration = try WorkoutConfiguration(mode: .intervals, workSeconds: 5, restSeconds: 5, rounds: 2)
        let engine = TimerEngine(configuration: configuration)
        for seconds in [3, 2, 1] {
            let elapsed = Duration.seconds(boundary - seconds)
            #expect(engine.cue(from: elapsed - .seconds(1), to: elapsed) == .countdown(seconds))
        }
        #expect(engine.cue(from: .seconds(boundary - 1), to: .seconds(boundary)) == .transition)
    }

    @Test func delayedUpdatesSkipObsoleteCuesAndFindCurrentPhase() {
        let engine = TimerEngine(configuration: .defaults(for: .emom))
        #expect(engine.cue(from: .zero, to: .seconds(180)) == .countdown(3))
        #expect(engine.cue(from: .zero, to: .seconds(190)) == nil)
        #expect(engine.snapshot(at: .seconds(190)).round == 4)
        #expect(engine.snapshot(at: .seconds(190)).remainingSeconds == 53)
    }

    @Test func negativeElapsedTimeIsClamped() {
        let engine = TimerEngine(configuration: .defaults(for: .rest))
        #expect(engine.snapshot(at: .seconds(-5)).remainingSeconds == 3)
    }
}
