@testable import FitnessTimer
import Testing

/// The control that Apple Watch Double Tap presses in each state: the most common action on that screen.
struct PrimaryActionTests {
    /// The running screen is not shown before the start or after the end, so there is nothing to press.
    @Test(arguments: WorkoutMode.allCases)
    func readyAndCompletedHaveNoPrimaryAction(mode: WorkoutMode) {
        #expect(resolve(.ready, mode, .ready) == nil)
        #expect(resolve(.completed, mode, .completed) == nil)
    }

    @Test(arguments: WorkoutMode.allCases)
    func leadInAndPausedTogglePause(mode: WorkoutMode) {
        #expect(resolve(.running, mode, .preparing) == .togglePause)
        #expect(resolve(.paused, mode, .preparing) == .togglePause)
        #expect(resolve(.paused, mode, .work) == .togglePause)
    }

    @Test func runningActionFollowsTheMode() {
        #expect(resolve(.running, .emom, .work) == .togglePause)
        #expect(resolve(.running, .intervals, .work) == .togglePause)
        #expect(resolve(.running, .intervals, .rest) == .togglePause)
        #expect(resolve(.running, .amrap, .work) == .addRound)
        #expect(resolve(.running, .rest, .work) == .startRest)
        #expect(resolve(.running, .rest, .rest) == .togglePause)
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
