import CoreGraphics
@testable import FitnessTimer
import Testing

/// The phone keeps its label sizes; the TV scales the phase label and prompt with the screen, and the clock takes
/// only the height the labels leave.
struct TimerDisplayMetricsTests {
    @Test func phoneKeepsItsLabelSizes() {
        let metrics = TimerDisplayMetrics(width: 390, height: 600, hasPhase: true, hasPrompt: true,
                                          hasProgress: true, maxClock: 480)
        #expect(metrics.phaseFont == 44)
        #expect(metrics.promptFont == 18)
        #expect(metrics.progressHeight == 10)
        #expect(metrics.spacing == 16)
        #expect(metrics.clockSize == 390 * 0.58)
    }

    @Test func shortDisplaysUseCompactLabels() {
        let metrics = TimerDisplayMetrics(width: 390, height: 250, hasPhase: true, hasPrompt: true,
                                          hasProgress: true, maxClock: 480)
        #expect(metrics.phaseFont == 28)
        #expect(metrics.promptFont == 14)
    }

    @Test func textScaleEnlargesTheLabelsAndTheClockStillFits() {
        let height: CGFloat = 760
        let metrics = TimerDisplayMetrics(width: 1730, height: height, hasPhase: true, hasPrompt: true,
                                          hasProgress: true, maxClock: .infinity, textScale: 2)
        #expect(metrics.phaseFont == 88)
        #expect(metrics.promptFont == 36)
        let labels = (55 + 26 + 10 + 3 * 16) * 2.0
        #expect(metrics.clockSize * 1.3 + labels <= height)
    }

    @Test func promptScaleEnlargesOnlyThePromptAndTheClockStillFits() {
        let height: CGFloat = 760
        let metrics = TimerDisplayMetrics(width: 1730, height: height, hasPhase: true, hasPrompt: true,
                                          hasProgress: true, maxClock: .infinity, textScale: 2, promptScale: 4)
        #expect(metrics.phaseFont == 88)
        #expect(metrics.promptFont == 72)
        let labels = (55 + 10 + 3 * 16) * 2.0 + 26 * 4
        #expect(metrics.clockSize * 1.3 + labels <= height)
    }

    @Test func missingLabelsLeaveTheirHeightToTheClock() {
        let full = TimerDisplayMetrics(width: 1730, height: 760, hasPhase: true, hasPrompt: true,
                                       hasProgress: true, maxClock: .infinity, textScale: 2)
        let clockOnly = TimerDisplayMetrics(width: 1730, height: 760, hasPhase: false, hasPrompt: false,
                                            hasProgress: false, maxClock: .infinity, textScale: 2)
        #expect(clockOnly.clockSize > full.clockSize)
    }
}
