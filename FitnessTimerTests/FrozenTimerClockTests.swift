@testable import FitnessTimer
import Foundation
import Testing

@MainActor
struct FrozenTimerClockTests {
    @Test func holdsStillAtZeroUntilTheFirstTickThenAtTheTarget() async throws {
        let base = SteppedClock()
        let clock = FrozenTimerClock(elapsed: .seconds(201), base: base)
        #expect(clock.now == .zero)
        try await clock.waitForNextUpdate()
        #expect(base.updates == 1)
        #expect(clock.now == .seconds(201))
        base.elapsed = .seconds(5)
        try await clock.waitForNextUpdate()
        #expect(clock.now == .seconds(201))
    }

    @Test func freezesARunningSessionAtTheDesignedMoment() async throws {
        let clock = FrozenTimerClock(elapsed: .seconds(201), base: SteppedClock())
        let session = TimerSession(clock: clock, cues: RecordingCuePlayer(), haptics: RecordingHapticPlayer(),
                                   screen: RecordingScreenController(), store: InMemoryWorkoutStore())
        session.start(.defaults(for: .emom))
        #expect(session.snapshot.phase == .preparing)
        try await clock.waitForNextUpdate()
        session.refresh()
        #expect(session.snapshot.phase == .work)
        #expect(session.snapshot.round == 4)
        #expect(session.snapshot.totalRounds == 10)
        #expect(session.snapshot.remainingSeconds == 42)
        session.pause()
        session.resume()
        session.refresh()
        #expect(session.snapshot.remainingSeconds == 42)
        session.reset()
    }
}
