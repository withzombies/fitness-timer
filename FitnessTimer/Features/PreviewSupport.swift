#if DEBUG
import SwiftUI

/// A preview clock that follows real time from an adjustable offset.
@MainActor
final class PreviewClock: TimerClock {
    private let clock = ContinuousClock()
    private let origin = ContinuousClock.now
    private var offset = Duration.zero

    var now: Duration {
        offset + origin.duration(to: clock.now)
    }

    func advance(by duration: Duration) {
        offset += duration
    }

    func waitForNextUpdate() async throws {
        try await clock.sleep(for: .milliseconds(50))
    }
}

/// Preview adapters that never play audio or haptics and never change idle-timer state.
@MainActor
final class SilentPreviewServices: CuePlaying, HapticPlaying, ScreenAwakeControlling {
    let isAvailable = true
    func play(_: TimerCue) {}
    func stop() {}
    func prepare() {}
    func play(_: HapticFeedback) {}
    func setKeepAwake(_: Bool) {}
}
#endif
