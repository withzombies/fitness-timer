@testable import FitnessTimer
import Foundation
import Testing

/// The phone, the external display and the Live Activity draw the same stage and background from a snapshot.
struct WorkoutStageTests {
    @Test func readySnapshotHasTheReadyStageAndNeutralTint() {
        let ready = TimerSnapshot.ready(configuration: .defaults(for: .intervals))
        #expect(WorkoutStage(snapshot: ready) == .ready)
        #expect(PhaseTint(mode: .intervals, phase: ready.phase) == .neutral)
    }

    @Test func preparationCountsDownWithANeutralTint() {
        let engine = TimerEngine(configuration: .defaults(for: .intervals))
        #expect(WorkoutStage(snapshot: engine.snapshot(at: .zero)) == .preparing(count: 3))
        #expect(WorkoutStage(snapshot: engine.snapshot(at: .seconds(1))) == .preparing(count: 2))
        #expect(PhaseTint(mode: .intervals, phase: engine.snapshot(at: .seconds(1)).phase) == .neutral)
    }

    @Test func intervalsWorkAndRestUseTheirPhaseTints() {
        let engine = TimerEngine(configuration: .defaults(for: .intervals))
        let work = engine.snapshot(at: .seconds(4))
        #expect(WorkoutStage(snapshot: work) == .active)
        #expect(PhaseTint(mode: .intervals, phase: work.phase) == .work)
        #expect(PhaseTint(mode: .intervals, phase: engine.snapshot(at: .seconds(34)).phase) == .rest)
    }

    @Test func onlyIntervalsTintTheScreen() {
        let snapshot = TimerEngine(configuration: .defaults(for: .emom)).snapshot(at: .seconds(10))
        #expect(PhaseTint(mode: .emom, phase: snapshot.phase) == .neutral)
    }

    @Test func completedStageFollowsTheFinalRound() {
        let snapshot = TimerEngine(configuration: .defaults(for: .emom)).snapshot(at: .seconds(604))
        #expect(WorkoutStage(snapshot: snapshot) == .completed)
        #expect(PhaseTint(mode: .intervals, phase: snapshot.phase) == .neutral)
    }
}

/// The phone and the external display draw the same round line from the session.
@MainActor
struct RoundSubtitleTests {
    @Test func emomAndIntervalsSubtitlesCountRounds() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .emom))
        fixture.clock.now = .seconds(201)
        fixture.session.refresh()
        #expect(subtitle(fixture)?.text.resolved(english) == "Round 4 of 10")
        #expect(subtitle(fixture)?.spoken.resolved(english) == "Round 4 of 10")
    }

    @Test func amrapSubtitleShowsElapsedTimeAndSpeaksItInWords() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .amrap))
        fixture.clock.now = .seconds(159)
        fixture.session.refresh()
        let line = RoundSubtitle(configuration: fixture.session.configuration, snapshot: fixture.session.snapshot,
                                 status: fixture.session.status, locale: english)
        #expect(line?.text.resolved(english) == "2:36 elapsed")
        #expect(line?.spoken.resolved(english) == "2 minutes, 36 seconds elapsed")
    }

    /// The clock already names the Rest-mode phase in large type, so a second line would repeat it.
    @Test func restModeHasNoSubtitle() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .rest))
        fixture.clock.now = .seconds(4)
        fixture.session.refresh()
        #expect(subtitle(fixture) == nil)
        fixture.session.pause()
        #expect(subtitle(fixture) == nil)
    }

    /// The Intervals clock already says PAUSED, so the line keeps the round.
    @Test func pausedIntervalsKeepTheRound() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .intervals))
        fixture.clock.now = .seconds(4)
        fixture.session.refresh()
        fixture.session.pause()
        #expect(subtitle(fixture)?.text.resolved(english) == "Round 1 of 5")
    }

    /// EMOM and AMRAP clocks show no phase, so the line says the workout is paused.
    @Test func pausedEmomAndAmrapSayPaused() {
        for mode in [WorkoutMode.emom, .amrap] {
            let fixture = SessionFixture()
            fixture.session.start(.defaults(for: mode))
            fixture.clock.now = .seconds(10)
            fixture.session.refresh()
            fixture.session.pause()
            #expect(subtitle(fixture)?.text.resolved(english) == "Paused")
        }
    }

    private func subtitle(_ fixture: SessionFixture) -> RoundSubtitle? {
        RoundSubtitle(configuration: fixture.session.configuration, snapshot: fixture.session.snapshot,
                      status: fixture.session.status, locale: english)
    }
}
