@testable import FitnessTimer
import Foundation
import Testing

@MainActor
struct ScaledTimerClockTests {
    @Test func parsesTheUITestLaunchArgument() {
        #expect(ScaledTimerClock.fromArguments(["app", "-uiTestClockScale", "10"])?.scale == 10)
        #expect(ScaledTimerClock.fromArguments(["app"]) == nil)
        #expect(ScaledTimerClock.fromArguments(["app", "-uiTestClockScale"]) == nil)
        #expect(ScaledTimerClock.fromArguments(["app", "-uiTestClockScale", "fast"]) == nil)
        #expect(ScaledTimerClock.fromArguments(["app", "-uiTestClockScale", "1"]) == nil)
        #expect(ScaledTimerClock.fromArguments(["app", "-uiTestClockScale", "51"]) == nil)
    }

    @Test func launchArgumentsChooseTheClock() {
        #expect(makeTimerClock(arguments: ["app"]) is ContinuousTimerClock)
        #expect(makeTimerClock(arguments: ["app", "-uiTestClockScale", "10"]) is ScaledTimerClock)
        // A store screenshot holds one designed moment, so the frozen clock wins over the fast one.
        #expect(makeTimerClock(arguments: ["app", "-uiTestClockScale", "10", "-storeScreenshotElapsedSeconds", "201"])
            is FrozenTimerClock)
    }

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
        let session = TimerSession(clock: ScaledTimerClock(base: base, scale: 10), cues: QuietCues(),
                                   haptics: NoHaptics(), screen: AwakeIgnored(), store: InMemoryWorkoutStore())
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

@MainActor
private final class QuietCues: CuePlaying {
    func play(_: TimerCue) throws {}
    func stop() {}
}

@MainActor
private final class NoHaptics: HapticPlaying {
    let isAvailable = false
    func prepare() {}
    func play(_: HapticFeedback) {}
}

@MainActor
private final class AwakeIgnored: ScreenAwakeControlling {
    func setKeepAwake(_: Bool) {}
}
