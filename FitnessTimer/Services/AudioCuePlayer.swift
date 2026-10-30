import AVFAudio
import Foundation

@MainActor
final class AudioCuePlayer: CuePlaying {
    private var players: [SoundAsset: AVAudioPlayer] = [:]
    private var preparationError: (any Error)?
    private var deactivationTask: Task<Void, Never>?
    private var isActive = false

    init() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            defer { try? session.setActive(false, options: [.notifyOthersOnDeactivation]) }
            for asset in SoundAsset.allCases {
                let player = try AVAudioPlayer(contentsOf: asset.url)
                guard player.prepareToPlay() else { throw PlaybackError.unavailable }
                players[asset] = player
            }
        } catch {
            preparationError = error
        }
    }

    func play(_ cue: TimerCue) throws {
        if let preparationError {
            throw preparationError
        }
        guard let player = players[SoundAsset(cue: cue)] else { throw PlaybackError.unavailable }
        deactivationTask?.cancel()
        for player in players.values {
            player.stop()
        }
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try session.setActive(true)
        isActive = true
        player.currentTime = 0
        guard player.play() else {
            deactivate()
            throw PlaybackError.unavailable
        }
        let duration = player.duration
        deactivationTask = Task { [weak self] in
            do {
                try await Task.sleep(for: .seconds(duration + 0.05))
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            self?.deactivate()
        }
    }

    func stop() {
        deactivationTask?.cancel()
        deactivationTask = nil
        for player in players.values {
            player.stop()
        }
        deactivate()
    }

    private func deactivate() {
        guard isActive else { return }
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
        isActive = false
    }

    private enum PlaybackError: Error {
        case unavailable
    }
}
