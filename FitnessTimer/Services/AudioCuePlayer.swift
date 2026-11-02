import AVFAudio
import Foundation
import os

nonisolated protocol AudioSessionControlling: Sendable {
    func setActive(_ active: Bool) async throws
}

/// Older OS activation APIs run on this actor rather than blocking the UI actor.
actor SystemAudioSessionController: AudioSessionControlling {
    func setActive(_ active: Bool) async throws {
        let session = AVAudioSession.sharedInstance()
        if active {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        }
        if #available(iOS 27, watchOS 27, *) {
            let succeeded: Bool = if active {
                try await session.activate()
            } else {
                try await session.deactivate(options: [.notifyOthersOnDeactivation])
            }
            guard succeeded else { throw CocoaError(.featureUnsupported) }
        } else {
            try session.setActive(active, options: active ? [] : [.notifyOthersOnDeactivation])
        }
    }
}

/// Player preparation/playback can activate hardware internally; keep those calls off MainActor too.
private actor SoundPlaybackEngine {
    private var players: [SoundAsset: AVAudioPlayer] = [:]
    /// 0 for UI tests and screenshot runs, so they make no sound; 1 otherwise.
    private let volume: Float

    init(isMuted: Bool) {
        volume = isMuted ? 0 : 1
    }

    func play(_ asset: SoundAsset) throws -> Duration {
        let player: AVAudioPlayer
        if let cached = players[asset] {
            player = cached
        } else {
            player = try AVAudioPlayer(contentsOf: asset.url)
            player.volume = volume
            players[asset] = player
        }
        player.currentTime = 0
        guard player.play() else { throw CocoaError(.featureUnsupported) }
        return .seconds(player.duration + 0.05)
    }

    func stop() {
        for player in players.values {
            player.stop()
        }
    }

    private var silence: AVAudioPlayer?

    /// Loops silence so iOS keeps the app running between cues while the phone is locked.
    func startSilence() throws {
        if silence == nil {
            let player = try AVAudioPlayer(data: Self.silentWAV)
            player.numberOfLoops = -1
            silence = player
        }
        guard silence?.play() == true else { throw CocoaError(.featureUnsupported) }
    }

    func stopSilence() {
        silence?.stop()
    }

    /// One second of 8 kHz, 16-bit mono PCM zeros in a WAV container, built in memory.
    private static let silentWAV: Data = {
        let sampleRate: UInt32 = 8000
        let dataSize = sampleRate * 2
        var wav = Data()
        func append(_ value: some FixedWidthInteger) {
            withUnsafeBytes(of: value.littleEndian) { wav.append(contentsOf: $0) }
        }
        wav.append(contentsOf: Array("RIFF".utf8))
        append(UInt32(36) + dataSize)
        wav.append(contentsOf: Array("WAVEfmt ".utf8))
        append(UInt32(16))
        append(UInt16(1)) // PCM
        append(UInt16(1)) // mono
        append(sampleRate)
        append(sampleRate * 2) // bytes per second
        append(UInt16(2)) // bytes per frame
        append(UInt16(16)) // bits per sample
        wav.append(contentsOf: Array("data".utf8))
        append(dataSize)
        wav.append(Data(count: Int(dataSize)))
        return wav
    }()
}

/// The app's cue player. UI tests and screenshot runs pass `AudioCuePlayer.muteArgument`, so a test run is silent on
/// the Mac's speakers while the whole audio path still runs.
@MainActor
func makeCuePlayer(arguments: [String]) -> AudioCuePlayer {
    AudioCuePlayer(isMuted: arguments.contains(AudioCuePlayer.muteArgument))
}

@MainActor
final class AudioCuePlayer: CuePlaying {
    static let muteArgument = "-muteCueAudio"

    /// Plays every cue at volume 0; the session, the players and the timing work as usual.
    let isMuted: Bool
    private(set) var playbackTask: Task<Void, Never>?
    /// True from the first queued sound until `stop()` queues the release.
    /// `stop()` runs at launch and on each pause or reset; without this it would
    /// deactivate a session the app never activated and start the audio hardware for nothing.
    private var needsRelease = false
    /// Held for a workout that runs in the background: the session stays on and silence loops between cues.
    private var isHeld = false
    /// True while the queued operation is a cue, which `enqueue(cancellingCue:_:)` may cancel.
    private var lastIsCue = false
    private let audioSession: any AudioSessionControlling
    private let playback: SoundPlaybackEngine
    private let notifications: NotificationCenter
    private var observers: [any NSObjectProtocol] = []

    init(isMuted: Bool = false, audioSession: any AudioSessionControlling = SystemAudioSessionController(),
         notifications: NotificationCenter = .default)
    {
        self.isMuted = isMuted
        self.audioSession = audioSession
        self.notifications = notifications
        playback = SoundPlaybackEngine(isMuted: isMuted)
        // Observed for the player's whole life, so a cue stops when a call begins even without a held workout.
        observers.append(notifications.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: .main,
            using: { [weak self] notification in
                let type = (notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt)
                    .flatMap(AVAudioSession.InterruptionType.init(rawValue:))
                MainActor.assumeIsolated { self?.handleInterruption(ended: type == .ended) }
            }))
        observers.append(notifications.addObserver(
            forName: AVAudioSession.mediaServicesWereResetNotification, object: nil, queue: .main,
            using: { [weak self] _ in MainActor.assumeIsolated { self?.handleMediaServicesReset() } }))
    }

    isolated deinit {
        for observer in observers {
            notifications.removeObserver(observer)
        }
    }

    /// A cue the system refuses is released and skipped; the next cue tries again, because a refusal can be brief,
    /// for example while the app is in the background.
    func play(_ cue: TimerCue) {
        let asset = SoundAsset(cue: cue)
        needsRelease = true
        // A held session is already on; switching it in the background is what iOS refuses.
        let switchesSession = !isHeld
        let audioSession = audioSession
        let playback = playback
        enqueue(cancellingCue: true) {
            guard !Task.isCancelled else { return }
            do {
                await playback.stop()
                if switchesSession {
                    try await audioSession.setActive(true)
                }
                guard !Task.isCancelled else { return }
                let duration = try await playback.play(asset)
                try await Task.sleep(for: duration)
                guard !Task.isCancelled else { return }
                await playback.stop()
                if switchesSession {
                    try await audioSession.setActive(false)
                }
            } catch is CancellationError {
                // The next queued operation releases or reuses the session.
            } catch {
                guard !Task.isCancelled else { return }
                backgroundLog.error("Cue failed: \(String(describing: error), privacy: .public)")
                await playback.stop()
                if switchesSession {
                    try? await audioSession.setActive(false)
                }
            }
        }
        lastIsCue = true
    }

    func stop() {
        guard needsRelease else { return }
        let playback = playback
        guard !isHeld else {
            // A held session stays on; only the cue stops.
            enqueue(cancellingCue: true) { await playback.stop() }
            return
        }
        needsRelease = false
        let audioSession = audioSession
        enqueue(cancellingCue: true) {
            await playback.stop()
            try? await audioSession.setActive(false)
        }
    }

    /// Keeps the audio session on, with silence looping between cues, until `release()`. iOS then keeps the app
    /// running while the phone is locked, and every cue plays without switching the session on in the background.
    func hold() {
        guard !isHeld else { return }
        isHeld = true
        needsRelease = true
        queueHold()
    }

    /// Ends a hold: the silence stops and the session switches off.
    func release() {
        guard isHeld else { return }
        isHeld = false
        needsRelease = false
        let audioSession = audioSession
        let playback = playback
        enqueue(cancellingCue: false) {
            await playback.stopSilence()
            await playback.stop()
            try? await audioSession.setActive(false)
            backgroundLog.notice("Audio released")
        }
    }

    /// A call, Siri or an alarm interrupts the session. When it begins, the cue stops and an unheld session is
    /// released. When it ends, a held session switches on again: iOS left it off.
    func handleInterruption(ended: Bool) {
        backgroundLog.notice("Audio interruption \(ended ? "ended" : "began", privacy: .public)")
        guard ended else {
            stop()
            return
        }
        resumeHold()
    }

    /// The media server restarted and left the session off; a held session switches on again.
    func handleMediaServicesReset() {
        backgroundLog.error("Media services were reset")
        resumeHold()
    }

    private func resumeHold() {
        guard isHeld else { return }
        queueHold()
    }

    private func queueHold() {
        let audioSession = audioSession
        let playback = playback
        enqueue(cancellingCue: false) {
            do {
                try await audioSession.setActive(true)
                try await playback.startSilence()
                backgroundLog.notice("Audio held with silence playing")
            } catch {
                backgroundLog.error("Audio hold failed: \(String(describing: error), privacy: .public)")
            }
        }
    }

    /// Runs `operation` after the queued one. With `cancellingCue`, a pending cue is cancelled first; only a cue may
    /// be cancelled, because cancelling a hold or a release could leave the session in the wrong state. The new
    /// operation is not a cue; `play(_:)` marks its own.
    private func enqueue(cancellingCue: Bool, _ operation: @escaping @Sendable () async -> Void) {
        let previous = playbackTask
        if cancellingCue, lastIsCue {
            previous?.cancel()
        }
        lastIsCue = false
        playbackTask = Task {
            await previous?.value
            await operation()
        }
    }
}

/// Background-run diagnostics: `log collect --device` on a Mac, then subsystem `dev.aquilon.fitnesstimer`.
nonisolated let backgroundLog = Logger(subsystem: "dev.aquilon.fitnesstimer", category: "background")
