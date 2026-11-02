@testable import FitnessTimer
import Foundation
import Testing

/// A background keep-alive lets a running workout continue while the app is away, so the Live Activity changes
/// phase and the cues sound. Without it, updates and cues stop while the app is away, and the session catches up
/// silently on return.
@MainActor
struct TimerSessionBackgroundTests {
    @Test func startBeginsTheKeepAliveInEveryMode() {
        for mode in WorkoutMode.allCases {
            let fixture = SessionFixture()
            fixture.session.start(.defaults(for: mode))
            #expect(fixture.background.beginCount == 1)
        }
    }

    @Test func theWorkoutKeepsMovingWhileTheAppIsAway() {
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
    }

    /// iOS can still suspend the app while away, for example during a call. When it runs again, the first update
    /// must show where the workout is now: one card update for the current phase, no replay of missed phases and
    /// no burst of missed cues.
    @Test func resumingAfterASuspensionShowsTheCurrentPhaseOnce() {
        let fixture = SessionFixture()
        fixture.background.grants = true
        fixture.session.start(.defaults(for: .intervals))
        fixture.clock.now = .seconds(10)
        fixture.session.refresh()
        fixture.session.setForeground(false)
        let shownBefore = fixture.activity.events.count
        let cuesBefore = fixture.audio.played.count
        // Suspended from 10 s to 160 s (3 s lead-in, then 60 s rounds): four phases pass unseen and the workout is
        // 37 s into round 3, so in its rest.
        fixture.clock.now = .seconds(160)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.round == 3)
        #expect(fixture.session.snapshot.phase == .rest)
        #expect(fixture.activity.events.count == shownBefore + 1)
        #expect(fixture.activity.events.last == .show(phase: .rest, elapsed: .seconds(160), isPaused: false))
        #expect(fixture.audio.played.count == cuesBefore)
    }

    @Test func resumingIntoTheEndOfTheWorkoutFinishesTheCard() {
        let fixture = SessionFixture()
        fixture.background.grants = true
        fixture.session.start(.defaults(for: .intervals))
        fixture.session.setForeground(false)
        fixture.clock.now = .seconds(400)
        fixture.session.refresh()
        #expect(fixture.session.status == .completed)
        #expect(fixture.activity.events.last == .finish(elapsed: .seconds(400)))
        #expect(fixture.background.endCount == 1)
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

    @Test func withoutTheKeepAliveTheAppStopsWhileAway() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .intervals))
        fixture.session.setForeground(false)
        fixture.clock.now = .seconds(33)
        fixture.session.refresh()
        #expect(fixture.session.snapshot.phase == .preparing)
    }

    @Test func pauseResetAndCompletionEndTheKeepAlive() {
        let fixture = SessionFixture()
        fixture.background.grants = true
        fixture.session.start(.defaults(for: .intervals))
        fixture.session.pause()
        #expect(fixture.background.endCount == 1)
        fixture.session.resume()
        #expect(fixture.background.beginCount == 2)
        fixture.session.reset()
        #expect(fixture.background.endCount == 2)

        fixture.session.start(.defaults(for: .amrap))
        fixture.clock.now = .seconds(603)
        fixture.session.refresh()
        #expect(fixture.session.status == .completed)
        #expect(fixture.background.endCount == 3)
    }
}
