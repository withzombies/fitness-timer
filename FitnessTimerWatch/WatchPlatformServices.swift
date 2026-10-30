import WatchKit

@MainActor
final class WatchCuePlayer: CuePlaying {
    private let audio = AudioCuePlayer()

    func play(_ cue: TimerCue) throws {
        let haptic: WKHapticType = switch cue {
        case .countdown: .click
        case .transition: .start
        case .completion: .success
        }
        WKInterfaceDevice.current().play(haptic)
        try audio.play(cue)
    }

    func stop() {
        audio.stop()
    }
}

@MainActor
struct WatchScreenController: ScreenAwakeControlling {
    /// watchOS owns screen sleep; this foreground timer requests no extended runtime.
    func setKeepAwake(_: Bool) {}
}
