@testable import FitnessTimer
import Foundation
import Testing

/// A background keep-alive lets a running workout continue while the app is away, so the Live Activity changes
/// phase and the cues sound. Without it, or after an interruption ends it, the session behaves as before.
@MainActor
struct TimerSessionBackgroundTests {
    @Test func startAndResumeBeginTheKeepAliveInEveryMode() {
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

    @Test func anInterruptionStopsUpdatesWhileAway() {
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
