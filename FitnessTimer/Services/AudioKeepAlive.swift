import AVFAudio
import os
import UIKit

/// Keeps a running workout going while the app is away, with no prompt and no system card: the cue player holds the
/// audio session and loops silence between cues, and a short background task covers the moment the app leaves the
/// screen. After a call, Siri or a media-services reset, iOS leaves the session off, so the hold is switched on
/// again; the timer catches up from elapsed time.
///
/// App Review guideline 2.5.4 allows the audio background mode for audible content. The cues are audible, and
/// the review notes must show them playing while the phone is locked.
///
/// The `background` log category records each step, and a line every 10 seconds while away, so a device log shows
/// when iOS suspends the app.
@MainActor
final class AudioKeepAlive: BackgroundRunning {
    private let cues: AudioCuePlayer
    private var bridge = UIBackgroundTaskIdentifier.invalid
    private var observers: [any NSObjectProtocol] = []
    private var heartbeat: Task<Void, Never>?
    private(set) var isRunning = false

    init(cues: AudioCuePlayer) {
        self.cues = cues
    }

    func begin() {
        end()
        isRunning = true
        backgroundLog.info("Keep-alive began")
        bridge = UIApplication.shared.beginBackgroundTask(withName: "Workout") { [weak self] in
            backgroundLog.info("Background bridge expired")
            self?.endBridge()
        }
        // Playing audio keeps the app running; a background task left open past 30 s risks termination.
        cues.hold(true) { [weak self] held in
            guard held else { return }
            self?.endBridge()
        }
        observe(AVAudioSession.interruptionNotification) { [weak self] notification in
            let type = (notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt)
                .flatMap(AVAudioSession.InterruptionType.init(rawValue:))
            let reason = notification.userInfo?[AVAudioSessionInterruptionReasonKey] as? UInt ?? 0
            let kind = type == .began ? "began" : "ended"
            backgroundLog.info("Audio interruption \(kind, privacy: .public), reason \(reason)")
            guard type == .ended else { return }
            Task { @MainActor in self?.cues.resumeHold() }
        }
        observe(AVAudioSession.mediaServicesWereResetNotification) { [weak self] _ in
            backgroundLog.error("Media services were reset")
            Task { @MainActor in self?.cues.resumeHold() }
        }
        observe(UIApplication.didEnterBackgroundNotification) { _ in
            backgroundLog.info("App entered the background")
        }
        observe(UIApplication.willEnterForegroundNotification) { _ in
            backgroundLog.info("App returns to the foreground")
        }
        heartbeat = Task {
            var seconds = 0
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(10))
                seconds += 10
                backgroundLog.info("Keep-alive alive at \(seconds) s")
            }
        }
    }

    func end() {
        guard isRunning else { return }
        isRunning = false
        cues.hold(false)
        for observer in observers {
            NotificationCenter.default.removeObserver(observer)
        }
        observers = []
        heartbeat?.cancel()
        heartbeat = nil
        endBridge()
        backgroundLog.info("Keep-alive ended")
    }

    private func observe(_ name: Notification.Name, _ handler: @escaping @Sendable (Notification) -> Void) {
        observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil,
                                                                using: handler))
    }

    private func endBridge() {
        guard bridge != .invalid else { return }
        UIApplication.shared.endBackgroundTask(bridge)
        bridge = .invalid
        backgroundLog.info("Background bridge ended")
    }
}
