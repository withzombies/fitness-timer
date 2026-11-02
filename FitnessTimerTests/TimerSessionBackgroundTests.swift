@testable import FitnessTimer
import Foundation
import Testing

/// Experiment: a continued-processing run keeps a timed workout moving while the app is away, so the Live Activity
/// changes phase and the cues sound. Without the run, the session behaves as before.
@MainActor
struct TimerSessionBackgroundTests {
    @Test func startBeginsARunForATimedWorkoutOnly() {
        let timed = SessionFixture()
        timed.session.start(.defaults(for: .intervals))
        #expect(timed.background.began == [BackgroundRunStatus(mode: .intervals, phase: .preparing, fraction: 0)])

        let rest = SessionFixture()
        rest.session.start(.defaults(for: .rest))
        #expect(rest.background.began.isEmpty)
    }

    @Test func aRunKeepsTheWorkoutMovingWhileTheAppIsAway() {
        let fixture = SessionFixture()
        fixture.background.grants = true
        fixture.session.start(.defaults(for: .intervals))
        fixture.clock.now = .seconds(30)
        fixture.session.refresh()
        fixture.session.setForeground(false)
        let hapticsBefore = fixture.haptics.events.count
        fixture.clock.now = .seconds(33)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.phase == .rest)
        #expect(fixture.activity.events.last == .show(phase: .rest, elapsed: .seconds(33), isPaused: false))
        #expect(fixture.audio.played.last == .transition)
        #expect(fixture.haptics.events.count == hapticsBefore)
        // 33 of 273 seconds, lead-in included.
        #expect(fixture.background.updates.last == BackgroundRunStatus(mode: .intervals, phase: .rest,
                                                                       fraction: 33.0 / 273.0))
    }

    @Test func withoutARunTheAppStopsWhileAway() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .intervals))
        fixture.session.setForeground(false)
        fixture.clock.now = .seconds(33)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.phase == .preparing)
    }

    @Test func anEndedRunStopsUpdatesWhileAway() {
        let fixture = SessionFixture()
        fixture.background.grants = true
        fixture.session.start(.defaults(for: .intervals))
        fixture.session.setForeground(false)
        let stops = fixture.audio.stopCount
        fixture.background.expire()
        #expect(fixture.audio.stopCount == stops + 1)
        fixture.clock.now = .seconds(33)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.phase == .preparing)
    }

    @Test func pauseResetAndCompletionEndTheRun() {
        let fixture = SessionFixture()
        fixture.background.grants = true
        fixture.session.start(.defaults(for: .intervals))
        fixture.session.pause()
        #expect(fixture.background.endCount == 1)
        fixture.session.resume()
        #expect(fixture.background.began.count == 2)
        fixture.session.reset()
        #expect(fixture.background.endCount == 2)

        fixture.session.start(.defaults(for: .amrap))
        fixture.clock.now = .seconds(603)
        fixture.session.refresh()
        #expect(fixture.session.status == .completed)
        #expect(fixture.background.endCount == 3)
    }
}
