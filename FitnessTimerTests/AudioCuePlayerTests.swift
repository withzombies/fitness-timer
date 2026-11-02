#if os(iOS) || os(watchOS)
import AVFAudio
@testable import FitnessTimer
import Testing

/// Every player here is muted: the tests check when the audio session switches, not loudness, and a verification run
/// must not beep through the Mac's speakers.
@MainActor
struct AudioCuePlayerTests {
    /// UI tests and screenshot runs play every cue at volume 0, so a test run is silent on the Mac's speakers while
    /// the whole audio path still runs.
    @Test func theMuteArgumentSilencesCuesAndANormalLaunchDoesNot() {
        #expect(makeCuePlayer(arguments: ["FitnessTimer", AudioCuePlayer.muteArgument]).isMuted)
        #expect(!makeCuePlayer(arguments: ["FitnessTimer"]).isMuted)
    }

    @Test func stoppingDuringActivationReleasesTheAudioSession() async {
        let controller = SuspendedAudioSession()
        let player = AudioCuePlayer(isMuted: true, audioSession: controller)
        player.play(.countdown(3))
        await controller.waitForActivation()
        player.stop()
        await controller.finishActivation()
        await controller.waitForRelease()
        #expect(await controller.wasReleasedAfterActivation)
    }

    /// Sessions and pauses call `stop()` before any sound plays, including once at launch.
    /// Deactivating a session the app never activated starts the audio hardware for nothing.
    @Test func stoppingBeforeAnySoundLeavesTheAudioSessionAlone() async {
        let controller = RecordingAudioSession()
        let player = AudioCuePlayer(isMuted: true, audioSession: controller)
        player.stop()
        player.stop()
        await player.playbackTask?.value
        #expect(await controller.calls.isEmpty)
    }

    @Test func stoppingAfterASoundReleasesTheAudioSessionOnce() async {
        let controller = RecordingAudioSession()
        let player = AudioCuePlayer(isMuted: true, audioSession: controller)
        player.play(.countdown(3))
        player.stop()
        player.stop()
        await player.playbackTask?.value
        #expect(await controller.calls == [false])
    }

    /// iOS can refuse a cue, for example while the app is in the background; that must not silence the rest.
    @Test func aFailedCueDoesNotSilenceTheNextOne() async {
        let controller = RefusingOnceAudioSession()
        let player = AudioCuePlayer(isMuted: true, audioSession: controller)
        player.play(.countdown(3))
        await player.playbackTask?.value
        player.play(.countdown(2))
        await player.playbackTask?.value
        #expect(await controller.activations == 2)
        player.stop()
        await player.playbackTask?.value
    }

    /// While held for a background workout, the session stays on: iOS refuses to turn it on again in the background,
    /// which silenced every locked cue on the device.
    @Test func aHeldSessionStaysOnAcrossCuesAndStops() async {
        let controller = RecordingAudioSession()
        let player = AudioCuePlayer(isMuted: true, audioSession: controller)
        player.hold()
        player.play(.countdown(3))
        await player.playbackTask?.value
        player.stop()
        player.play(.transition)
        await player.playbackTask?.value
        #expect(await controller.calls == [true])
        player.release()
        await player.playbackTask?.value
        #expect(await controller.calls == [true, false])
    }

    /// After a call or Siri, iOS leaves the session off; a held workout must switch it on again.
    @Test func anEndedInterruptionSwitchesAHeldSessionOnAgain() async {
        let controller = RecordingAudioSession()
        let player = AudioCuePlayer(isMuted: true, audioSession: controller)
        player.hold()
        player.handleInterruption(ended: true)
        await player.playbackTask?.value
        #expect(await controller.calls == [true, true])
        player.release()
        await player.playbackTask?.value
    }

    /// Without a hold, the next cue switches the session on itself; an ended interruption changes nothing.
    @Test func anEndedInterruptionLeavesAnUnheldSessionAlone() async {
        let controller = RecordingAudioSession()
        let player = AudioCuePlayer(isMuted: true, audioSession: controller)
        player.handleInterruption(ended: true)
        player.handleMediaServicesReset()
        await player.playbackTask?.value
        #expect(await controller.calls.isEmpty)
    }

    /// A call that begins during a cue stops the cue and releases the session before the cue can play.
    @Test func aBeganInterruptionStopsThePlayingCue() async {
        let controller = RecordingAudioSession()
        let notifications = NotificationCenter()
        let player = AudioCuePlayer(isMuted: true, audioSession: controller, notifications: notifications)
        player.play(.countdown(3))
        let began = AVAudioSession.InterruptionType.began.rawValue
        notifications.post(name: AVAudioSession.interruptionNotification, object: nil,
                           userInfo: [AVAudioSessionInterruptionTypeKey: began])
        await player.playbackTask?.value
        #expect(await controller.calls == [false])
    }

    /// The media server restarted with the session off; a held workout must switch it on again.
    @Test func aMediaServicesResetSwitchesAHeldSessionOnAgain() async {
        let controller = RecordingAudioSession()
        let notifications = NotificationCenter()
        let player = AudioCuePlayer(isMuted: true, audioSession: controller, notifications: notifications)
        player.hold()
        notifications.post(name: AVAudioSession.mediaServicesWereResetNotification, object: nil)
        await player.playbackTask?.value
        #expect(await controller.calls == [true, true])
        player.release()
        await player.playbackTask?.value
    }

    @Test func holdingTwiceOrReleasingWithoutAHoldDoesNothing() async {
        let controller = RecordingAudioSession()
        let player = AudioCuePlayer(isMuted: true, audioSession: controller)
        player.release()
        player.hold()
        player.hold()
        await player.playbackTask?.value
        player.release()
        player.release()
        await player.playbackTask?.value
        #expect(await controller.calls == [true, false])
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
        let player = AudioCuePlayer(isMuted: true)
        defer { player.stop() }
        #expect(audioSession.category == .soloAmbient)
    }
}

private actor RefusingOnceAudioSession: AudioSessionControlling {
    private(set) var activations = 0

    func setActive(_ active: Bool) async throws {
        guard active else { return }
        activations += 1
        if activations == 1 {
            throw CocoaError(.featureUnsupported)
        }
    }
}

private actor RecordingAudioSession: AudioSessionControlling {
    private(set) var calls: [Bool] = []

    func setActive(_ active: Bool) async throws {
        calls.append(active)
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
