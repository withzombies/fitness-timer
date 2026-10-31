import CoreGraphics
@testable import FitnessTimer
import Testing

struct SegmentWidthsTests {
    @Test func spareSpaceIsSharedEquallyOnTopOfEachIdealWidth() {
        #expect(SegmentWidths.fitting([40, 80], in: 160) == [60, 100])
    }

    @Test func exactFitKeepsTheIdealWidths() {
        #expect(SegmentWidths.fitting([40, 80, 20], in: 140) == [40, 80, 20])
    }

    @Test func tooLittleSpaceShrinksEverySegmentByTheSameFactor() {
        #expect(SegmentWidths.fitting([40, 80], in: 60) == [20, 40])
    }

    /// The bug this replaces: equal segments gave "INTERVALLES" the width of "EMOM".
    @Test(arguments: [100, 236, 320] as [CGFloat])
    func longerLabelsNeverGetLessRoom(available: CGFloat) {
        let widths = SegmentWidths.fitting([44, 61, 50, 93], in: available)
        #expect(widths[3] > widths[0])
        #expect(widths[1] > widths[0])
        #expect(abs(widths.reduce(0, +) - available) < 0.001)
    }

    @Test func emptyOrZeroIdealsSplitTheSpaceEvenly() {
        #expect(SegmentWidths.fitting([], in: 100) == [])
        #expect(SegmentWidths.fitting([0, 0], in: 10) == [5, 5])
        #expect(SegmentWidths.fitting([40, 80], in: -5) == [0, 0])
    }
}
