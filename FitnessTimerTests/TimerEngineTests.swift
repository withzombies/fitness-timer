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
        let configuration = try WorkoutConfiguration(mode: .intervals, workSeconds: 5, restSeconds: 4, rounds: 2)
        let engine = TimerEngine(configuration: configuration)
        #expect(engine.snapshot(at: .seconds(7)).phase == .work)
        #expect(engine.snapshot(at: .seconds(8)).phase == .rest)
        #expect(engine.snapshot(at: .seconds(8)).remainingSeconds == 4)
        #expect(engine.snapshot(at: .seconds(12)).phase == .work)
        #expect(engine.snapshot(at: .seconds(12)).round == 2)
        #expect(engine.snapshot(at: .seconds(17)).phase == .completed)
    }

    @Test(arguments: [WorkoutMode.amrap, .rest])
    func singleCountdownFinishesAtZero(mode: WorkoutMode) throws {
        let engine = try TimerEngine(configuration: WorkoutConfiguration(mode: mode, workSeconds: 5))
        #expect(engine.snapshot(at: .seconds(7)).remainingSeconds == 1)
        #expect(engine.snapshot(at: .seconds(8)).phase == .completed)
        #expect(engine.snapshot(at: .seconds(100)).remainingSeconds == 0)
    }

    @Test func restModeUsesRecoveryLabel() {
        let engine = TimerEngine(configuration: .defaults(for: .rest))
        #expect(engine.snapshot(at: .seconds(3)).phase == .rest)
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

    @Test func delayedUpdatesSkipObsoleteCuesAndFindCurrentPhase() {
        let engine = TimerEngine(configuration: .defaults(for: .emom))
        #expect(engine.cue(from: .zero, to: .seconds(180)) == .countdown(3))
        #expect(engine.cue(from: .zero, to: .seconds(190)) == nil)
        #expect(engine.snapshot(at: .seconds(190)).round == 4)
        #expect(engine.snapshot(at: .seconds(190)).remainingSeconds == 53)
    }

    @Test func shortIntervalsOnlyCountAvailableSeconds() throws {
        let engine = try TimerEngine(configuration: WorkoutConfiguration(mode: .emom, workSeconds: 2, rounds: 2))
        #expect(engine.snapshot(at: .seconds(3)).countdown == 2)
        #expect(engine.snapshot(at: .seconds(4)).countdown == 1)
        #expect(engine.snapshot(at: .seconds(5)).round == 2)
        #expect(engine.snapshot(at: .seconds(7)).phase == .completed)
    }

    @Test func negativeElapsedTimeIsClamped() {
        let engine = TimerEngine(configuration: .defaults(for: .rest))
        #expect(engine.snapshot(at: .seconds(-5)).remainingSeconds == 3)
    }
}
