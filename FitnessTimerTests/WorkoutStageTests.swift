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

/// The phone, the external display and the watch draw the same result line when a workout ends.
struct CompletionLineTests {
    @Test func timedWorkoutsShowTheTotalTime() {
        let emom = WorkoutConfiguration.defaults(for: .emom)
        let inEnglish = CompletionLine(configuration: emom, countedRounds: 0, locale: english)
        #expect(inEnglish.text.resolved(english) == "10:00 complete")
        #expect(inEnglish.spoken.resolved(english) == "10 minutes complete")
        let inSpanish = CompletionLine(configuration: emom, countedRounds: 0, locale: spanish)
        #expect(inSpanish.text.resolved(spanish) == "Tiempo total: 10:00")
        #expect(inSpanish.spoken.resolved(spanish) == "Tiempo total: 10 minutos")
    }

    @Test func amrapShowsTheRoundsInTheTimeCap() {
        let amrap = WorkoutConfiguration.defaults(for: .amrap)
        let inEnglish = CompletionLine(configuration: amrap, countedRounds: 7, locale: english)
        #expect(inEnglish.text.resolved(english) == "7 rounds in 10:00")
        #expect(inEnglish.spoken.resolved(english) == "7 rounds in 10 minutes")
        let inSpanish = CompletionLine(configuration: amrap, countedRounds: 1, locale: spanish)
        #expect(inSpanish.text.resolved(spanish) == "1 ronda en 10:00")
        #expect(inSpanish.spoken.resolved(spanish) == "1 ronda en 10 minutos")
    }

    @Test func roundsUseThePluralForms() {
        #expect(LocalizedStringResource.rounds(1).resolved(english) == "1 round")
        #expect(LocalizedStringResource.rounds(7).resolved(spanish) == "7 rondas")
    }
}

/// The round list beside the EMOM and Intervals clocks on wide screens.
struct RoundScheduleEntryTests {
    @Test func emomMarksFinishedCurrentAndUpcomingRounds() throws {
        let configuration = try WorkoutConfiguration(mode: .emom, workSeconds: 60, rounds: 3)
        let snapshot = TimerEngine(configuration: configuration).snapshot(at: .seconds(73))
        #expect(RoundScheduleEntry.schedule(configuration: configuration, snapshot: snapshot)
            == [.finished, .current(50), .upcoming(60)])
    }

    /// During rest the current round counts down the rest; later rounds still show the work time.
    @Test func intervalsRestCountsDownTheRestInTheCurrentRound() throws {
        let configuration = try WorkoutConfiguration(mode: .intervals, workSeconds: 20, restSeconds: 10, rounds: 3)
        let snapshot = TimerEngine(configuration: configuration).snapshot(at: .seconds(27))
        #expect(snapshot.phase == .rest)
        #expect(RoundScheduleEntry.schedule(configuration: configuration, snapshot: snapshot)
            == [.current(6), .upcoming(20), .upcoming(20)])
    }
}
