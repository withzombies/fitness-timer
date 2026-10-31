@testable import FitnessTimer
import Foundation
import Testing

/// The phone and the external display draw the same stage, background and round line from these values.
@MainActor
struct WorkoutStageTests {
    @Test func readySessionHasTheReadyStageAndNeutralTint() {
        let fixture = SessionFixture()
        #expect(stage(fixture) == .ready)
        #expect(tint(fixture, mode: .intervals) == .neutral)
    }

    @Test func preparationCountsDownWithANeutralTint() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .intervals))
        #expect(stage(fixture) == .preparing(count: 3))
        fixture.clock.now = .seconds(1)
        fixture.session.refresh()
        #expect(stage(fixture) == .preparing(count: 2))
        #expect(tint(fixture, mode: .intervals) == .neutral)
    }

    @Test func intervalsWorkAndRestUseTheirPhaseTints() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .intervals))
        fixture.clock.now = .seconds(4)
        fixture.session.refresh()
        #expect(stage(fixture) == .active)
        #expect(tint(fixture, mode: .intervals) == .work)
        fixture.clock.now = .seconds(34)
        fixture.session.refresh()
        #expect(tint(fixture, mode: .intervals) == .rest)
        fixture.session.pause()
        #expect(tint(fixture, mode: .intervals) == .rest)
    }

    @Test func onlyIntervalsTintTheScreen() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .emom))
        fixture.clock.now = .seconds(10)
        fixture.session.refresh()
        #expect(tint(fixture, mode: .emom) == .neutral)
    }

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

    @Test func completedStageFollowsTheFinalRound() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .emom))
        fixture.clock.now = .seconds(604)
        fixture.session.refresh()
        #expect(stage(fixture) == .completed)
        #expect(tint(fixture, mode: .emom) == .neutral)
    }

    private func stage(_ fixture: SessionFixture) -> WorkoutStage {
        WorkoutStage(status: fixture.session.status, snapshot: fixture.session.snapshot)
    }

    private func tint(_ fixture: SessionFixture, mode: WorkoutMode) -> PhaseTint {
        PhaseTint(mode: mode, status: fixture.session.status, phase: fixture.session.snapshot.phase)
    }

    private func subtitle(_ fixture: SessionFixture) -> RoundSubtitle? {
        RoundSubtitle(configuration: fixture.session.configuration, snapshot: fixture.session.snapshot,
                      status: fixture.session.status, locale: english)
    }
}
