@testable import FitnessTimer
import Testing

/// The control that Apple Watch Double Tap presses in each state: the most common action on that screen.
struct PrimaryActionTests {
    @Test(arguments: WorkoutMode.allCases)
    func readyStartsAndCompletedReturnsToSetup(mode: WorkoutMode) {
        #expect(resolve(.ready, mode, .ready) == .start)
        #expect(resolve(.completed, mode, .completed) == .reset)
    }

    @Test(arguments: WorkoutMode.allCases)
    func leadInPausesAndPausedResumes(mode: WorkoutMode) {
        #expect(resolve(.running, mode, .preparing) == .pause)
        #expect(resolve(.paused, mode, .preparing) == .resume)
        #expect(resolve(.paused, mode, .work) == .resume)
    }

    @Test func runningActionFollowsTheMode() {
        #expect(resolve(.running, .emom, .work) == .pause)
        #expect(resolve(.running, .intervals, .work) == .pause)
        #expect(resolve(.running, .intervals, .rest) == .pause)
        #expect(resolve(.running, .amrap, .work) == .addRound)
        #expect(resolve(.running, .rest, .work) == .startRest)
        #expect(resolve(.running, .rest, .rest) == .pause)
    }

    /// The controls page is a list, where Double Tap scrolls instead (HIG).
    @Test func controlsPageHasNoPrimaryAction() {
        #expect(PrimaryAction.resolve(status: .running, mode: .emom, phase: .work, isControlsPage: true) == nil)
        #expect(PrimaryAction.resolve(status: .paused, mode: .amrap, phase: .work, isControlsPage: true) == nil)
    }

    private func resolve(_ status: SessionStatus, _ mode: WorkoutMode, _ phase: TimerPhase) -> PrimaryAction? {
        PrimaryAction.resolve(status: status, mode: mode, phase: phase, isControlsPage: false)
    }
}
