# Context

Studied:
- Read in full: Apple DTS, "On Log Noise", https://developer.apple.com/forums/thread/115461: fix messages that point to your code; messages with no failure and no API you use are noise; file a bug to silence them.
- Search summaries only (not read in full): Apple Developer Forums 774092 (LoudnessManager plist stream error with AVQueuePlayer) and 655326 (AVAudioPlayer console errors on the simulator): same CoreAudio lines from system playback code, no app fix.
- Search summary only: Apple CFPlugIn reference for `CFPlugInAddInstanceForFactory`: the HAL plug-in registration that logs `AddInstanceForFactory`.
- `docs/research/features/haptics-spoken-cues.md`: `AudioCuePlayer` activates and deactivates the session around each sound by design; keep that.

Evidence (scratch: /private/tmp/claude-501/-Users-ryan-src-fitnesstimer/01836032-3f5b-4645-bcda-a03cbd7b18d0/scratchpad):
- The assigned iPhone Air (ACEEE8AC…) runs iOS 26.5, not 27.2. Reproduction used a private simulator "Console Logs iPhone Air 27.2" (3B7DF0DE-CCD9-4764-B9B7-9DD369F2104A). The gate uses the assigned simulators.
- LLDB: `AddInstanceForFactory` at launch comes from `-[AVAudioSession deactivateWithOptions:]` → `HALSystem::InitializeDevices()`. Caller: `TimerSession.setForeground` → `cancelUpdates()` → `AudioCuePlayer.stop()` at launch.
- Blank app: no lines with `Text` only; PointerUI and `cannot add handler` with SwiftUI `Button`s; CA Event lines on some runs; AudioConverter -304 with `CHHapticEngine.capabilitiesForHardware()`; AddInstanceForFactory, carc, EnhanceDialogue, LoudnessManager with one `AVAudioPlayer.play()`; objc duplicate AX class when app accessibility is on.
- LLDB: `IOSurfaceClientSetSurfaceNotify` comes from `RB::SurfacePool` (SwiftUI RenderBox) in a Core Animation commit.
- Not reproduced: `AX Safe category …SLHighlightDisambiguationPillViewAccessibility`, `NSMapGet … NULL`. No app code uses NSMapTable or accessibility bundles.
- After the fix: no AddInstanceForFactory at launch on iOS (3 runs) and watchOS (2 runs); before the fix it appeared on every watch launch (2 runs) and iOS launch.

RED: `AudioCuePlayerTests.stoppingBeforeAnySoundLeavesTheAudioSessionAlone` and `stoppingAfterASoundReleasesTheAudioSessionOnce` failed (session calls not empty / two releases). GREEN: 90 iOS unit tests passed.
