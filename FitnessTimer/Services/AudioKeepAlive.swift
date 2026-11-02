import AVFAudio
import UIKit

/// Keeps a running workout going while the app is away, with no prompt and no system card: the cue player holds the
/// audio session and loops silence between cues, and a short background task covers the moment the app leaves the
/// screen. A phone call or Siri interrupts the audio, which ends the keep-alive; the session then falls back to its
/// suspended behaviour until the app returns.
///
/// App Review guideline 2.5.4 allows the audio background mode for audible content. The cues are audible, and
/// the review notes must show them playing while the phone is locked.
@MainActor
final class AudioKeepAlive: BackgroundRunning {
    private let cues: AudioCuePlayer
    private var onEnd: (@MainActor () -> Void)?
    private var bridge = UIBackgroundTaskIdentifier.invalid
    private var interruptionObserver: (any NSObjectProtocol)?
    private(set) var isRunning = false

    init(cues: AudioCuePlayer) {
        self.cues = cues
    }

    func begin(onEnd: @escaping @MainActor () -> Void) {
        end()
        isRunning = true
        self.onEnd = onEnd
        cues.hold(true)
        bridge = UIApplication.shared.beginBackgroundTask(withName: "Workout") { [weak self] in
            self?.endBridge()
        }
        let interruption: @Sendable (Notification) -> Void = { [weak self] notification in
            let raw = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            guard raw.flatMap(AVAudioSession.InterruptionType.init(rawValue:)) == .began else { return }
            Task { @MainActor in self?.interrupted() }
        }
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: nil, using: interruption)
    }

    func end() {
        guard isRunning else { return }
        isRunning = false
        onEnd = nil
        cues.hold(false)
        if let interruptionObserver {
            NotificationCenter.default.removeObserver(interruptionObserver)
        }
        interruptionObserver = nil
        endBridge()
    }

    private func interrupted() {
        guard isRunning else { return }
        let onEnd = onEnd
        end()
        onEnd?()
    }

    private func endBridge() {
        guard bridge != .invalid else { return }
        UIApplication.shared.endBackgroundTask(bridge)
        bridge = .invalid
    }
}
