@testable import FitnessTimer
import Foundation
import Testing

struct WorkoutActivityDisplayTests {
    private let now = Date(timeIntervalSinceReferenceDate: 1000)

    private func display(_ mode: WorkoutMode, elapsed: Int, restStartedAt: Int? = nil, isPaused: Bool = false,
                         isStale: Bool = false) -> WorkoutActivityDisplay
    {
        let engine = TimerEngine(configuration: .defaults(for: mode), restStartedAt: restStartedAt.map { .seconds($0) })
        let progress = WorkoutProgress(engine: engine, elapsed: .seconds(elapsed), isPaused: isPaused)
        return WorkoutActivityDisplay(state: WorkoutActivityState(progress: progress, now: now), isStale: isStale)
    }

    @Test func theWorkoutClockLeadsAndThePhaseCountsDownBesideItsName() {
        // The card is on screen only while the app is suspended, so the large clock is the one the system keeps
        // right by itself; the phase clock reaches 0:00 at the boundary, which marks the phase line as ended.
        let display = display(.intervals, elapsed: 35)
        #expect(display.mode.key == "INTERVALS")
        #expect(display.headline.key == "Rest")
        #expect(display.round?.key == "Round %lld of %lld")
        #expect(display.clock == .countdown(now - 35 ... now + 238))
        #expect(display.clockIsWorkoutTime)
        #expect(display.phaseClock == .countdown(now - 2 ... now + 28))
        #expect(display.tint == .rest)
    }

    @Test func leadInSaysGetReady() {
        let display = display(.emom, elapsed: 1)
        #expect(display.headline.key == "Get ready")
        #expect(display.phaseClock == .countdown(now - 1 ... now + 2))
        #expect(display.round == nil)
    }

    @Test func aPhaseThatEndsTheWorkoutHasNoSecondClock() {
        let display = display(.amrap, elapsed: 63)
        #expect(display.clock == .countdown(now - 63 ... now + 540))
        #expect(display.phaseClock == nil)
        #expect(display.round == nil)
    }

    @Test func pausedSaysSoAndStopsTheClocks() {
        let display = display(.intervals, elapsed: 35, isPaused: true)
        #expect(display.headline.key == "Paused")
        #expect(display.pausedAt == now)
        #expect(display.round?.key == "Round %lld of %lld")
    }

    @Test func pausedClocksGiveTheirTimeAtThePause() {
        // The system timer does not stop at its pause time on the card, so a paused clock is drawn as text.
        let display = display(.intervals, elapsed: 35, isPaused: true)
        #expect(display.clock?.seconds(at: now) == 238)
        #expect(display.phaseClock?.seconds(at: now) == 28)
        #expect(WorkoutActivityDisplay.Clock.countdown(now ... now + 10).seconds(at: now + 0.4) == 10)
        #expect(WorkoutActivityDisplay.Clock.countdown(now ... now + 10).seconds(at: now + 11) == 0)
        #expect(WorkoutActivityDisplay.Clock.countUp(from: now).seconds(at: now + 7.9) == 7)
    }

    @Test func staleCardHidesThePhaseAndKeepsTheWorkoutClock() {
        let display = display(.intervals, elapsed: 35, isStale: true)
        #expect(display.headline.key == "Open FIT TMR to update")
        #expect(display.round == nil)
        #expect(display.clock == .countdown(now - 35 ... now + 238))
        #expect(display.clockIsWorkoutTime)
        #expect(display.phaseClock == nil)
        #expect(display.tint == .neutral)
    }

    @Test func staleLastPhaseIsComplete() {
        let display = display(.amrap, elapsed: 63, isStale: true)
        #expect(display.headline.key == "Complete")
        #expect(display.clock == nil)
    }

    @Test func completedWorkoutIsComplete() {
        let display = display(.emom, elapsed: 603)
        #expect(display.headline.key == "Complete")
        #expect(display.clock == nil)
        #expect(display.phaseClock == nil)
    }

    @Test func restModeHasNoWorkoutClockSoThePhaseClockLeads() {
        let display = display(.rest, elapsed: 10)
        #expect(display.headline.key == "Work")
        #expect(display.clock == .countUp(from: now - 7))
        #expect(!display.clockIsWorkoutTime)
        #expect(display.phaseClock == nil)
        #expect(display.round == nil)
    }

    @Test func compactIslandShowsTheIntervalInItsPhaseColour() {
        // Owner's choice until the app runs in the background: the interval countdown and colour stop at the
        // first boundary after the app is suspended, until the app updates the card again.
        let rest = display(.intervals, elapsed: 35)
        #expect(rest.compactClock == .countdown(now - 2 ... now + 28))
        #expect(rest.compactTint == .rest)
        let work = display(.intervals, elapsed: 10)
        #expect(work.compactClock == .countdown(now - 7 ... now + 23))
        #expect(work.compactTint == .work)
    }

    @Test func compactIslandColoursOnlyWhatCannotGoOutOfDate() {
        // EMOM and AMRAP only have work, so orange is always right; REST hands over to work by itself, so a
        // colour would be wrong after the recovery; the lead-in ends after three seconds.
        #expect(display(.emom, elapsed: 10).compactTint == .work)
        #expect(display(.emom, elapsed: 10).compactClock == .countdown(now - 7 ... now + 53))
        #expect(display(.amrap, elapsed: 63).compactTint == .work)
        #expect(display(.amrap, elapsed: 63).compactClock == .countdown(now - 63 ... now + 540))
        #expect(display(.rest, elapsed: 50, restStartedAt: 20).compactTint == .neutral)
        #expect(display(.rest, elapsed: 50, restStartedAt: 20).compactClock == .downThenUp(now + 60))
        #expect(display(.intervals, elapsed: 1).compactTint == .neutral)
        #expect(display(.intervals, elapsed: 35, isStale: true).compactTint == .neutral)
        #expect(display(.intervals, elapsed: 35, isStale: true).compactClock == .countdown(now - 35 ... now + 238))
    }

    @Test func restModeRecoveryHandsOverToWorkWithoutTheApp() {
        // The system does not redraw the card at a boundary, even on the Always-On display, so each clock must
        // stay true by itself: the large clock counts down to the end of the recovery and then up from it, and
        // the work line starts counting at the same moment. The recovery line has no clock of its own: the
        // system rounds a countdown up and this large clock down, so the two would differ by a second.
        let display = display(.rest, elapsed: 50, restStartedAt: 20)
        #expect(display.headline.key == "Rest")
        #expect(display.clock == .downThenUp(now + 60))
        #expect(display.phaseClock == nil)
        #expect(display.nextHeadline?.key == "Work")
        #expect(display.nextClock == .countUp(from: now + 60))
        #expect(!display.clockIsWorkoutTime)
    }

    @Test func restModeIconIsNotAPauseSymbol() {
        // The app's REST symbol is a pause circle; on the island it would look like a paused workout.
        #expect(display(.rest, elapsed: 10).symbol == "dumbbell.fill")
        #expect(display(.intervals, elapsed: 10).symbol == WorkoutMode.intervals.symbol)
    }

    @Test func restModeLeadInHandsOverToWorkTheSameWay() {
        let display = display(.rest, elapsed: 1)
        #expect(display.headline.key == "Get ready")
        #expect(display.clock == .downThenUp(now + 2))
        #expect(display.nextClock == .countUp(from: now + 2))
    }

    @Test func onlyRestModeShowsTheNextPhase() {
        #expect(display(.intervals, elapsed: 35).nextClock == nil)
        #expect(display(.rest, elapsed: 10).nextClock == nil)
    }

    @Test func downThenUpClockCountsBothWays() {
        let clock = WorkoutActivityDisplay.Clock.downThenUp(now + 10)
        #expect(clock.seconds(at: now + 0.4) == 10)
        #expect(clock.seconds(at: now + 10) == 0)
        #expect(clock.seconds(at: now + 13.6) == 3)
    }

    @Test func staleRestModeRecoveryBecomesWorkFromItsEnd() {
        // After the recovery, work counts up until the athlete starts the next rest: that is always right.
        let display = display(.rest, elapsed: 50, restStartedAt: 20, isStale: true)
        #expect(display.headline.key == "Work")
        #expect(display.clock == .countUp(from: now + 60))
    }
}
