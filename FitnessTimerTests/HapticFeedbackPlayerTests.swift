#if os(iOS)
import CoreHaptics
@testable import FitnessTimer
import Testing

@MainActor
struct HapticFeedbackPlayerTests {
    @Test func hardwareCheckFollowsCoreHapticsCapabilities() {
        #expect(HapticFeedbackPlayer.hardwareSupportsHaptics(arguments: ["app"])
            == CHHapticEngine.capabilitiesForHardware().supportsHaptics)
    }

    @Test func uiTestsCanAssumeHapticHardwareOnSimulators() {
        #expect(HapticFeedbackPlayer.hardwareSupportsHaptics(arguments: ["app", "-assumeHapticHardware"]))
    }
}
#endif
