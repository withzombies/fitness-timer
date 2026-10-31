@testable import FitnessTimer
import Foundation
import Testing

@MainActor
struct FrozenTimerClockTests {
    @Test func parsesTheStoreScreenshotLaunchArgument() {
        let clock = FrozenTimerClock.fromArguments(["app", "-storeScreenshotElapsedSeconds", "201"])
        #expect(clock != nil)
        #expect(FrozenTimerClock.fromArguments(["app"]) == nil)
        #expect(FrozenTimerClock.fromArguments(["app", "-storeScreenshotElapsedSeconds"]) == nil)
        #expect(FrozenTimerClock.fromArguments(["app", "-storeScreenshotElapsedSeconds", "soon"]) == nil)
        #expect(FrozenTimerClock.fromArguments(["app", "-storeScreenshotElapsedSeconds", "-4"]) == nil)
    }

    @Test func holdsStillAtZeroUntilTheFirstTickThenAtTheTarget() async throws {
        let clock = FrozenTimerClock(elapsed: .seconds(201))
        #expect(clock.now == .zero)
        try await clock.waitForNextUpdate()
        #expect(clock.now == .seconds(201))
        try await clock.waitForNextUpdate()
        #expect(clock.now == .seconds(201))
    }

    @Test func freezesARunningSessionAtTheDesignedMoment() async throws {
        let clock = FrozenTimerClock(elapsed: .seconds(201))
        let session = TimerSession(clock: clock, cues: SilentCuePlayer(), haptics: SilentHapticPlayer(),
                                   screen: IgnoredScreenController(), store: InMemoryWorkoutStore())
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

@MainActor
private final class SilentCuePlayer: CuePlaying {
    func play(_: TimerCue) throws {}
    func stop() {}
}

@MainActor
private final class SilentHapticPlayer: HapticPlaying {
    let isAvailable = false
    func prepare() {}
    func play(_: HapticFeedback) {}
}

@MainActor
private final class IgnoredScreenController: ScreenAwakeControlling {
    func setKeepAwake(_: Bool) {}
}
