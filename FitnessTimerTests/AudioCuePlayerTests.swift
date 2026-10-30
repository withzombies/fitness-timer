#if os(iOS)
import AVFAudio
@testable import FitnessTimer
import Testing

@MainActor
struct AudioCuePlayerTests {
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
        #expect(audioSession.category == .playback)
        #expect(audioSession.categoryOptions.contains(.mixWithOthers))
    }
}
#endif
