@testable import FitnessTimer
import Foundation
import Testing

/// Experiment: a continued-processing run keeps a workout moving while the app is away, so the Live Activity
/// changes phase and the cues sound. Without the run, the session behaves as before.
@MainActor
struct TimerSessionBackgroundTests {
    @Test func startBeginsARunInEveryMode() {
        let timed = SessionFixture()
        timed.session.start(.defaults(for: .intervals))
        // The lead-in has no round yet.
        let leadIn = BackgroundRunStatus(mode: .intervals, phase: .preparing, round: nil, totalRounds: 5, fraction: 0)
        #expect(timed.background.began == [leadIn])

        let rest = SessionFixture()
        rest.session.start(.defaults(for: .rest))
        let restLeadIn = BackgroundRunStatus(mode: .rest, phase: .preparing, round: nil, totalRounds: 1, fraction: 0)
        #expect(rest.background.began == [restLeadIn])
    }

    @Test func restProgressKeepsRisingWithoutAnEnd() {
        // REST has no total, and the system may end a run whose progress stalls, so progress rises every second
        // toward a horizon that moves with it: elapsed ÷ (elapsed + 10 minutes).
        let fixture = SessionFixture()
        fixture.background.grants = true
        fixture.session.start(.defaults(for: .rest))
        fixture.clock.now = .seconds(600)
        fixture.session.refresh()
        #expect(fixture.background.updates.last?.fraction == 0.5)
        fixture.clock.now = .seconds(1800)
        fixture.session.refresh()
        #expect(fixture.background.updates.last?.fraction == 0.75)
    }

    @Test func restKeepsItsRecoveryCuesWhileAway() {
        let fixture = SessionFixture()
        fixture.background.grants = true
        fixture.session.start(.defaults(for: .rest))
        fixture.clock.now = .seconds(10)
        fixture.session.startRest()
        fixture.session.setForeground(false)
        fixture.clock.now = .seconds(100)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.phase == .work)
        #expect(fixture.audio.played.last == .transition)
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
        let firstRest = BackgroundRunStatus(mode: .intervals, phase: .rest, round: 1, totalRounds: 5,
                                            fraction: 33.0 / 273.0)
        #expect(fixture.background.updates.last == firstRest)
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
