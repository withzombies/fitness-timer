@testable import FitnessTimer
import Foundation
import Testing

struct WorkoutActivityStateTests {
    private let now = Date(timeIntervalSinceReferenceDate: 1000)

    private func state(_ configuration: WorkoutConfiguration, elapsed: Int, restStartedAt: Int? = nil,
                       isPaused: Bool = false) -> WorkoutActivityState
    {
        let engine = TimerEngine(configuration: configuration, restStartedAt: restStartedAt.map { .seconds($0) })
        let progress = WorkoutProgress(engine: engine, elapsed: .seconds(elapsed), isPaused: isPaused)
        return WorkoutActivityState(progress: progress, now: now)
    }

    @Test func intervalsRestPhaseEndsAtTheBoundaryAndTheWorkoutLater() {
        // 30 s work, 30 s rest, 5 rounds: 270 s after the 3 s lead-in. 35 s is 2 s into the first rest.
        let state = state(.defaults(for: .intervals), elapsed: 35)
        #expect(state.mode == .intervals)
        #expect(state.phase == .rest)
        #expect(state.round == 1)
        #expect(state.totalRounds == 5)
        #expect(state.phaseStart == now - 2)
        #expect(state.phaseEnd == now + 28)
        #expect(state.workoutEnd == now + 238)
        #expect(state.pausedAt == nil)
        #expect(state.staleDate == now + 28)
        #expect(!state.endsWorkout)
    }

    @Test func lastPhaseEndsTheWorkout() {
        // Round 5 work starts at 3 + 240 s; Intervals have no rest after the last work.
        let state = state(.defaults(for: .intervals), elapsed: 248)
        #expect(state.phase == .work)
        #expect(state.round == 5)
        #expect(state.phaseEnd == now + 25)
        #expect(state.workoutEnd == now + 25)
        #expect(state.endsWorkout)
    }

    @Test func amrapHasOnePhaseThatEndsTheWorkout() {
        let state = state(.defaults(for: .amrap), elapsed: 63)
        #expect(state.phase == .work)
        #expect(state.phaseEnd == now + 540)
        #expect(state.endsWorkout)
    }

    @Test func leadInEndsAfterThreeSeconds() {
        let state = state(.defaults(for: .emom), elapsed: 1)
        #expect(state.phase == .preparing)
        #expect(state.phaseStart == now - 1)
        #expect(state.phaseEnd == now + 2)
        #expect(state.workoutEnd == now + 602)
        #expect(!state.endsWorkout)
    }

    @Test func restModeWorkCountsUpWithoutAnEnd() {
        let state = state(.defaults(for: .rest), elapsed: 10)
        #expect(state.phase == .work)
        #expect(state.phaseStart == now - 7)
        #expect(state.phaseEnd == nil)
        #expect(state.workoutEnd == nil)
        #expect(state.staleDate == nil)
        #expect(!state.endsWorkout)
    }

    @Test func restModeRecoveryCountsDown() {
        let state = state(.defaults(for: .rest), elapsed: 50, restStartedAt: 20)
        #expect(state.phase == .rest)
        #expect(state.phaseStart == now - 30)
        #expect(state.phaseEnd == now + 60)
        #expect(state.workoutEnd == nil)
        #expect(state.staleDate == now + 60)
    }

    @Test func pausedTimesStopAtNowAndNeverGoStale() {
        let state = state(.defaults(for: .intervals), elapsed: 35, isPaused: true)
        #expect(state.pausedAt == now)
        #expect(state.phaseEnd == now + 28)
        #expect(state.staleDate == nil)
    }

    @Test func completedWorkoutHasNoClock() {
        let state = state(.defaults(for: .intervals), elapsed: 273)
        #expect(state.phase == .completed)
        #expect(state.round == 5)
        #expect(state.phaseEnd == nil)
        #expect(state.workoutEnd == nil)
        #expect(state.staleDate == nil)
    }

    @Test func onlyIntervalsTintThePhase() {
        #expect(state(.defaults(for: .intervals), elapsed: 35).tint == .rest)
        #expect(state(.defaults(for: .intervals), elapsed: 10).tint == .work)
        #expect(state(.defaults(for: .intervals), elapsed: 1).tint == .neutral)
        #expect(state(.defaults(for: .emom), elapsed: 10).tint == .neutral)
    }

    @Test func stateSurvivesEncoding() throws {
        let state = state(.defaults(for: .intervals), elapsed: 35, isPaused: true)
        let decoded = try JSONDecoder().decode(WorkoutActivityState.self, from: JSONEncoder().encode(state))
        #expect(decoded == state)
    }
}
