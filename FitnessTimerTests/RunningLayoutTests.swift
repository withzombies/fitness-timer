import CoreGraphics
@testable import FitnessTimer
import Testing

/// The running screen gives the clock the height that the header, round controls, rail, muted label and buttons
/// leave. A wide window moves the round schedule or the round counter into a side column, except in rest mode.
struct RunningLayoutTests {
    private func layout(_ mode: WorkoutMode, rounds: Int = 10, phase: TimerPhase = .work, width: CGFloat = 390,
                        height: CGFloat, isWide: Bool = false, isSoundEnabled: Bool = true) -> RunningLayout
    {
        let configuration = WorkoutConfiguration(inRangeMode: mode, work: 60, rest: 30, rounds: rounds)
        return RunningLayout(size: CGSize(width: width, height: height), isWide: isWide, headerHeight: 64,
                             configuration: configuration, phase: phase, isSoundEnabled: isSoundEnabled)
    }

    @Test func narrowEMOMLeavesRoomForTheRail() {
        let layout = layout(.emom, height: 700)
        #expect(!layout.isWide)
        #expect(!layout.compact)
        #expect(layout.spacing == 16)
        #expect(layout.railHeight == 28)
        #expect(layout.displayWidth == 390)
        // 700 - header 64 - controls 76 - rail 28 - 5 gaps × 16 - spacers 24
        #expect(layout.displayHeight == 428)
    }

    @Test func emomWithMoreThanTwentyRoundsHasNoRail() {
        let layout = layout(.emom, rounds: 21, height: 700)
        #expect(layout.railHeight == nil)
        // 700 - 64 - 76 - 4 gaps × 16 - 24
        #expect(layout.displayHeight == 472)
    }

    @Test func compactMutedAMRAPLeavesRoomForTheRoundCounterAndTheMutedLabel() {
        let layout = layout(.amrap, height: 600, isSoundEnabled: false)
        #expect(layout.compact)
        #expect(layout.spacing == 8)
        #expect(layout.controlHeight == 52)
        #expect(layout.railHeight == nil)
        // 600 - 64 - controls 52 - rounds 100 - 6 gaps × 8 - muted label 36
        #expect(layout.displayHeight == 300)
    }

    @Test func restModeStaysNarrowAndOpenWorkStacksTwoControlRows() {
        let layout = layout(.rest, phase: .work, width: 900, height: 800, isWide: true)
        #expect(!layout.isWide)
        #expect(layout.displayWidth == 900)
        // 800 - 64 - (2 × 76 + 12) - 4 gaps × 16 - 24
        #expect(layout.displayHeight == 484)
        let resting = self.layout(.rest, phase: .rest, width: 900, height: 800, isWide: true)
        #expect(resting.displayHeight == 572)
    }

    @Test func wideIntervalsMoveTheControlsAndScheduleToTheSideColumn() {
        let layout = layout(.intervals, width: 900, height: 500, isWide: true)
        #expect(layout.isWide)
        #expect(layout.compact)
        #expect(layout.railHeight == nil)
        #expect(layout.displayWidth == 900 * 0.64)
        #expect(layout.sideWidth == 900 * 0.32)
        // 500 - 64 - 4 gaps × 8
        #expect(layout.displayHeight == 404)
        // 500 - controls 52 - spacing 8
        #expect(layout.scheduleHeight == 440)
    }

    @Test func wideAMRAPKeepsItsControlsUnderTheClock() {
        let layout = layout(.amrap, width: 900, height: 700, isWide: true)
        #expect(layout.isWide)
        // 700 - 64 - controls 76 - 4 gaps × 16 - 24
        #expect(layout.displayHeight == 472)
    }

    @Test func theClockAndScheduleKeepAMinimumHeight() {
        #expect(layout(.emom, height: 200).displayHeight == 56)
        #expect(layout(.intervals, width: 900, height: 100, isWide: true).scheduleHeight == 80)
    }

    @Test(arguments: [
        (CGSize(width: 540, height: 400), false, true),
        (CGSize(width: 539, height: 400), false, false),
        (CGSize(width: 600, height: 600), false, false),
        (CGSize(width: 600, height: 700), false, false),
        (CGSize(width: 900, height: 500), true, false)
    ])
    func wideNeedsALandscapeWindowOfAtLeast540PointsAndStandardText(size: CGSize, isAccessibilitySize: Bool,
                                                                    expected: Bool)
    {
        #expect(RunningLayout.isWide(size: size, isAccessibilitySize: isAccessibilitySize) == expected)
    }
}
