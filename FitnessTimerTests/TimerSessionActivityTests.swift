@testable import FitnessTimer
import Foundation
import Testing

/// The session tells the Live Activity about phase and status changes only, never about each display refresh.
@MainActor
struct TimerSessionActivityTests {
    @Test func startShowsTheLeadInAndEachNewPhaseOnce() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .intervals))
        #expect(fixture.activity.events == [.show(phase: .preparing, elapsed: .zero, isPaused: false)])
        fixture.clock.now = .seconds(1)
        fixture.session.refresh()
        #expect(fixture.activity.events.count == 1)
        fixture.clock.now = .seconds(3)
        fixture.session.refresh()
        fixture.clock.now = .seconds(20)
        fixture.session.refresh()
        fixture.clock.now = .seconds(33)
        fixture.session.refresh()
        #expect(fixture.activity.events == [shown(.preparing, at: 0), shown(.work, at: 3), shown(.rest, at: 33)])
    }

    private func shown(_ phase: TimerPhase, at seconds: Int) -> RecordingWorkoutActivity.Event {
        .show(phase: phase, elapsed: .seconds(seconds), isPaused: false)
    }

    @Test func boundariesWhileInTheBackgroundAreShownOnReturn() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .emom))
        fixture.session.setForeground(false)
        fixture.clock.now = .seconds(200)
        fixture.session.refresh()
        #expect(fixture.activity.events.count == 1)
        fixture.session.setForeground(true)
        #expect(fixture.activity.events.last == .show(phase: .work, elapsed: .seconds(200), isPaused: false))
        #expect(fixture.activity.events.count == 2)
    }

    @Test func pauseAndResumeAreShown() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .amrap))
        fixture.clock.now = .seconds(10)
        fixture.session.pause()
        #expect(fixture.activity.events.last == .show(phase: .work, elapsed: .seconds(10), isPaused: true))
        fixture.clock.now = .seconds(50)
        fixture.session.resume()
        #expect(fixture.activity.events.last == .show(phase: .work, elapsed: .seconds(10), isPaused: false))
    }

    @Test func startRestShowsTheRecovery() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .rest))
        fixture.clock.now = .seconds(20)
        fixture.session.refresh()
        fixture.session.startRest()
        #expect(fixture.activity.events.last == .show(phase: .rest, elapsed: .seconds(20), isPaused: false))
    }

    @Test func eachRestFlipIsShownOnce() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .rest))
        fixture.clock.now = .seconds(3)
        fixture.session.refresh()
        fixture.clock.now = .seconds(20)
        fixture.session.startRest()
        fixture.clock.now = .seconds(110)
        fixture.session.refresh()
        fixture.session.refresh()
        fixture.clock.now = .seconds(130)
        fixture.session.startRest()
        let flips = [shown(.preparing, at: 0), shown(.work, at: 3), shown(.rest, at: 20), shown(.work, at: 110)]
        #expect(fixture.activity.events == flips + [shown(.rest, at: 130)])
    }

    @Test func completionFinishesTheActivityOnce() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .intervals))
        fixture.clock.now = .seconds(273)
        fixture.session.refresh()
        fixture.session.refresh()
        #expect(fixture.activity.events.last == .finish(elapsed: .seconds(273)))
        #expect(fixture.activity.events.count(where: { $0 == .finish(elapsed: .seconds(273)) }) == 1)
        fixture.session.reset()
        #expect(fixture.activity.events.last == .finish(elapsed: .seconds(273)))
    }

    @Test func resetRemovesTheActivityOnce() {
        let fixture = SessionFixture()
        fixture.session.reset()
        #expect(fixture.activity.events.isEmpty)
        fixture.session.start(.defaults(for: .emom))
        fixture.session.reset()
        fixture.session.reset()
        #expect(fixture.activity.events.last == .remove)
        #expect(fixture.activity.events.count == 2)
    }

    @Test func aNewWorkoutAfterCompletionShowsAgain() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .amrap))
        fixture.clock.now = .seconds(603)
        fixture.session.refresh()
        fixture.session.start(.defaults(for: .amrap))
        #expect(fixture.activity.events.last == .show(phase: .preparing, elapsed: .zero, isPaused: false))
    }
}
