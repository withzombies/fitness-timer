import WatchKit

@MainActor
struct WatchHapticPlayer: HapticPlaying {
    let isAvailable = true

    /// `WKInterfaceDevice` has no preparation step.
    func prepare() {}

    func play(_ feedback: HapticFeedback) {
        let haptic: WKHapticType = switch feedback {
        case .lightImpact: .click
        case .heavyImpact: .start
        case .success: .success
        }
        WKInterfaceDevice.current().play(haptic)
    }
}

@MainActor
struct WatchScreenController: ScreenAwakeControlling {
    /// watchOS owns screen sleep; this foreground timer requests no extended runtime.
    func setKeepAwake(_: Bool) {}
}
