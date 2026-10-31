import AVFAudio
import Foundation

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

    func play(_ asset: SoundAsset) throws -> Duration {
        let player: AVAudioPlayer
        if let cached = players[asset] {
            player = cached
        } else {
            player = try AVAudioPlayer(contentsOf: asset.url)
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
}

@MainActor
final class AudioCuePlayer: CuePlaying {
    private var playbackError: (any Error)?
    private(set) var playbackTask: Task<Void, Never>?
    /// True from the first queued sound until `stop()` queues the release.
    /// `stop()` runs at launch and on each pause or reset; without this it would
    /// deactivate a session the app never activated and start the audio hardware for nothing.
    private var needsRelease = false
    private let audioSession: any AudioSessionControlling
    private let playback = SoundPlaybackEngine()

    init(audioSession: any AudioSessionControlling = SystemAudioSessionController()) {
        self.audioSession = audioSession
    }

    func play(_ cue: TimerCue) throws {
        if let playbackError {
            throw playbackError
        }
        let asset = SoundAsset(cue: cue)
        _ = try asset.url
        needsRelease = true
        let previous = playbackTask
        previous?.cancel()
        let audioSession = audioSession
        let playback = playback
        playbackTask = Task { [weak self] in
            await previous?.value
            guard !Task.isCancelled else { return }
            do {
                await playback.stop()
                try await audioSession.setActive(true)
                guard !Task.isCancelled else { return }
                let duration = try await playback.play(asset)
                try await Task.sleep(for: duration)
                guard !Task.isCancelled else { return }
                await playback.stop()
                try await audioSession.setActive(false)
            } catch is CancellationError {
                // The next queued operation releases or reuses the session.
            } catch {
                guard !Task.isCancelled else { return }
                self?.playbackError = error
                await playback.stop()
                try? await audioSession.setActive(false)
            }
        }
    }

    func stop() {
        guard needsRelease else { return }
        needsRelease = false
        let previous = playbackTask
        previous?.cancel()
        let audioSession = audioSession
        let playback = playback
        playbackTask = Task {
            await previous?.value
            await playback.stop()
            try? await audioSession.setActive(false)
        }
    }
}
