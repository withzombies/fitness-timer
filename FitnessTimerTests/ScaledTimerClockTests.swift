@testable import FitnessTimer
import Foundation
import Testing

@MainActor
struct ScaledTimerClockTests {
    @Test func runsTheBaseClockFaster() async throws {
        let base = SteppedClock()
        let clock = ScaledTimerClock(base: base, scale: 10)
        #expect(clock.now == .zero)
        try await clock.waitForNextUpdate()
        #expect(base.updates == 1)
        base.elapsed = .milliseconds(350)
        #expect(clock.now == .milliseconds(3500))
    }

    /// The three-second lead-in ends after 0.3 real seconds, so UI tests do not wait for it.
    @Test func endsTheLeadInAfterATenthOfTheTime() {
        let base = SteppedClock()
        let session = TimerSession(clock: ScaledTimerClock(base: base, scale: 10), cues: RecordingCuePlayer(),
                                   haptics: RecordingHapticPlayer(), screen: RecordingScreenController(),
                                   store: InMemoryWorkoutStore())
        session.start(.defaults(for: .emom))
        #expect(session.snapshot.phase == .preparing)
        base.elapsed = .milliseconds(310)
        session.refresh()
        #expect(session.snapshot.phase == .work)
        session.reset()
    }
}

@MainActor
private final class SteppedClock: TimerClock {
    var elapsed = Duration.zero
    private(set) var updates = 0

    var now: Duration {
        elapsed
    }

    func waitForNextUpdate() async throws {
        updates += 1
    }
}
