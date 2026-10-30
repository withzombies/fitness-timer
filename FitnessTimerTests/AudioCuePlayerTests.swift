#if os(iOS) || os(watchOS)
import AVFAudio
@testable import FitnessTimer
import Testing

@MainActor
struct AudioCuePlayerTests {
    @Test func stoppingDuringActivationReleasesTheAudioSession() async throws {
        let controller = SuspendedAudioSession()
        let player = AudioCuePlayer(audioSession: controller)
        try player.play(.countdown(3))
        await controller.waitForActivation()
        player.stop()
        await controller.finishActivation()
        await controller.waitForRelease()
        #expect(await controller.wasReleasedAfterActivation)
    }

    @Test func preparingSoundsPreservesOtherAppsAudio() throws {
        let audioSession = AVAudioSession.sharedInstance()
        let previousCategory = audioSession.category
        let previousMode = audioSession.mode
        let previousOptions = audioSession.categoryOptions
        defer {
            try? audioSession.setCategory(previousCategory, mode: previousMode, options: previousOptions)
        }
        try audioSession.setCategory(.soloAmbient)
        let player = AudioCuePlayer()
        defer { player.stop() }
        #expect(audioSession.category == .soloAmbient)
    }
}

private actor SuspendedAudioSession: AudioSessionControlling {
    private var activation: CheckedContinuation<Void, Never>?
    private var activationWaiter: CheckedContinuation<Void, Never>?
    private var releaseWaiter: CheckedContinuation<Void, Never>?
    private var startedActivation = false
    private(set) var wasReleasedAfterActivation = false

    func setActive(_ active: Bool) async throws {
        if active {
            startedActivation = true
            activationWaiter?.resume()
            activationWaiter = nil
            await withCheckedContinuation { activation = $0 }
        } else if startedActivation {
            wasReleasedAfterActivation = true
            releaseWaiter?.resume()
            releaseWaiter = nil
        }
    }

    func waitForActivation() async {
        guard !startedActivation else { return }
        await withCheckedContinuation { activationWaiter = $0 }
    }

    func finishActivation() {
        activation?.resume()
        activation = nil
    }

    func waitForRelease() async {
        guard !wasReleasedAfterActivation else { return }
        await withCheckedContinuation { releaseWaiter = $0 }
    }
}
#endif
