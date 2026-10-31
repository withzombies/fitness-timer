import CoreHaptics
import UIKit

/// System haptic patterns: light and heavy impacts and the success notification.
/// Each generator is prepared again after it plays so the next countdown second is on time.
@MainActor
final class HapticFeedbackPlayer: HapticPlaying {
    let isAvailable: Bool
    private let light = UIImpactFeedbackGenerator(style: .light)
    private let heavy = UIImpactFeedbackGenerator(style: .heavy)
    private let notification = UINotificationFeedbackGenerator()

    init(isAvailable: Bool) {
        self.isAvailable = isAvailable
    }

    /// Simulators report no haptic hardware; UI tests pass `-assumeHapticHardware` to show the control.
    static func hardwareSupportsHaptics(arguments: [String]) -> Bool {
        arguments.contains("-assumeHapticHardware") || CHHapticEngine.capabilitiesForHardware().supportsHaptics
    }

    func prepare() {
        guard isAvailable else { return }
        light.prepare()
        heavy.prepare()
        notification.prepare()
    }

    func play(_ feedback: HapticFeedback) {
        guard isAvailable else { return }
        switch feedback {
        case .lightImpact: light.impactOccurred()
        case .heavyImpact: heavy.impactOccurred()
        case .success: notification.notificationOccurred(.success)
        }
        prepare()
    }
}
