@testable import FitnessTimer
import Testing

struct HapticFeedbackTests {
    @Test(arguments: [3, 2, 1])
    func countdownSecondsTapLightly(second: Int) {
        #expect(HapticFeedback(cue: .countdown(second)) == .lightImpact)
    }

    @Test func phaseChangesTapHarderThanTheCountdown() {
        #expect(HapticFeedback(cue: .transition) == .heavyImpact)
    }

    @Test func completionPlaysTheSuccessPattern() {
        #expect(HapticFeedback(cue: .completion) == .success)
    }
}
