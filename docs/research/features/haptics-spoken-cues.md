# iPhone haptics, spoken cues and VoiceOver announcements

The watch already plays `WKHapticType` haptics in `WatchCuePlayer`, but the iPhone `AudioCuePlayer` is audio only. This document proposes haptic cues, short spoken cues ("Rest", "Round 3") and VoiceOver announcements on iPhone. Each one is a separate `CuePlaying` implementation. A composite cue player wraps them around `AudioCuePlayer`, so unit tests assert the sequence with fakes. Recommendation: **Do**.

## Implemented

Status: haptics complete on 2026-10-31 (branch `feature/iphone-haptics`, merged into `main`). Spoken cues and VoiceOver announcements are not started. The design is simpler than the plan below:

- `HapticFeedback(cue:)` maps `.countdown` to a light impact, `.transition` to a heavy impact and `.completion` to the success notification. `.countdown(1)` uses the same light impact as 3 and 2.
- Haptics are a second injected dependency, `HapticPlaying`, not a composite `CuePlaying`. `CuePlaying` and `AudioCuePlayer` did not change.
- `TimerSession` has `isSoundEnabled` and `isHapticsEnabled` as two independent settings (no `CuePreferences` type). On the watch, muting sound no longer stops haptics.
- iPhone: `HapticFeedbackPlayer` uses UIKit feedback generators, prepares them one second before each 3-2-1 countdown and after each tap, and checks `CHHapticEngine.capabilitiesForHardware().supportsHaptics`. The haptics button is hidden when it is false. Watch: `WatchHapticPlayer` keeps the `WKHapticType` mapping and has its own haptics row.
- The haptics setting is stored with the sound setting (store key `workout.hapticsEnabled`, added at merge) and restored at launch on iPhone and Apple Watch.
- Not verified: the feel on a physical iPhone, the silent-switch and System Haptics behavior, and an iPad without a haptics button.

Follow-ups: spoken cues (`AVSpeechSynthesizer`) and VoiceOver phase announcements, as planned below.

## What

- Haptics on iPhone for `.countdown`, `.transition` and `.completion` cues through `UIImpactFeedbackGenerator` and `UINotificationFeedbackGenerator`.
- Spoken cues through `AVSpeechSynthesizer`: the next phase name at each transition, the round number in EMOM and Intervals, and "Done" at completion. Countdown seconds stay as beeps.
- VoiceOver announcements through `AccessibilityNotification.Announcement` at each phase change.
- User settings for sound, haptics and voice. The existing "Mute" control becomes a master switch.
- No change to the watch: it keeps `WKHapticType` and the shared beeps.

## Why

- A phone in a pocket or on a bench is often not heard. A tap and a spoken phase name work without a look at the screen.
- The HIG asks apps to pair haptics with sound and visuals, and to make haptics optional.
- VoiceOver users hear digits but not phase changes today. An announcement at each boundary gives the missing context.
- The cue pipeline is already pure: `TimerEngine.cue(from:to:)` returns one `TimerCue` per boundary, and `TimerSession.reconcile` calls `cues.play`. New channels do not change timing.

## Why not

- Most iPads have no Taptic Engine. Apple lists iPad as unsupported for Core Haptics. The haptic channel must check capability and stay hidden on iPad.
- `AudioCuePlayer` activates and deactivates the session around each sound. A speech utterance that runs past the deactivation can fail or be cut. The design below avoids that.
- Spoken cues can duplicate VoiceOver speech. The app must not speak twice.
- Apple does not document how the Ring/Silent switch affects `UIFeedbackGenerator`. The device behavior must be checked by hand.

## How

### Changes to this repository

- `FitnessTimer/Timing/TimerEngine.swift`: change `TimerCue.transition` to `.transition(to: TimerPhase, round: Int)`. `cue(from:to:)` already has the `to` snapshot. Update `SoundAsset(cue:)` in `FitnessTimer/Domain/SoundAsset.swift`, `WatchCuePlayer` and the existing tests.
- `FitnessTimer/Domain/CuePreferences.swift` (new): `struct CuePreferences: Equatable, Sendable { var sound, haptics, voice: Bool }`.
- `FitnessTimer/Timing/TimerDependencies.swift`: change `CuePlaying.play` to `play(_ cue: TimerCue, preferences: CuePreferences) throws`. Keep `stop()`.
- `FitnessTimer/Services/CompositeCuePlayer.swift` (new): `@MainActor final class CompositeCuePlayer: CuePlaying`. It calls each child in order, continues after a throwing child, and rethrows the first error.
- `FitnessTimer/Services/HapticCuePlayer.swift` (new, iOS only): wraps a `@MainActor protocol HapticPlaying { func impact(_:); func notification(_:) }`. The production type holds one `UIImpactFeedbackGenerator` and one `UINotificationFeedbackGenerator`. It calls `prepare()` when a countdown starts. It returns `nil` from a factory when `CHHapticEngine.capabilitiesForHardware().supportsHaptics` is false.
- `FitnessTimer/Services/SpeechCuePlayer.swift` (new): wraps a `@MainActor protocol SpeechSpeaking { func speak(_ text: String); func stopSpeaking() }`. The production type owns an `AVSpeechSynthesizer` with `usesApplicationAudioSession = false`, so the system manages a separate session that ducks other audio and does not touch the `AudioCuePlayer` activation sequence. It skips speech when `UIAccessibility.isVoiceOverRunning` is true.
- `FitnessTimer/Services/VoiceOverCueAnnouncer.swift` (new): posts `AccessibilityNotification.Announcement` with `accessibilitySpeechAnnouncementPriority = .high` for completion and default priority for transitions.
- `FitnessTimer/Timing/TimerSession.swift`: replace `isSoundEnabled` with `cuePreferences`. Keep the `didSet` that calls `cues.stop()` when all channels are off. Pass `cuePreferences` to `play`.
- `FitnessTimer/Features/TimerTheme.swift` (the `sound.toggle` button near line 61) and `FitnessTimer/Features/RunningWorkoutView.swift` (muted-state rows near lines 45 and 85): show a menu with three toggles. Hide the haptics toggle when the haptic player is `nil`.
- `FitnessTimerWatch/WatchControlsView.swift`: keep the single "Mute cues" button bound to `sound` and `haptics` together.
- `FitnessTimer/App/FitnessTimerApp.swift`: build `CompositeCuePlayer(players: [AudioCuePlayer(), HapticCuePlayer.make(), SpeechCuePlayer(), VoiceOverCueAnnouncer()].compactMap { $0 })`.
- Persist `CuePreferences` through the `WorkoutStore` from `persistence-presets.md` when it exists. Until then it stays in memory.
- Tests: `FitnessTimerTests/TimerEngineTests.swift`, `TimerSessionTests.swift`, `SoundAssetTests.swift`, plus `CompositeCuePlayerTests.swift`, `HapticCuePlayerTests.swift` and `SpeechCuePlayerTests.swift` (new, under `FitnessTimerTests/`). Wrap UIKit-only tests in `#if os(iOS)`.
- No `FitnessTimer.xcodeproj/project.pbxproj`, entitlement or Info.plist change. `AVSpeechSynthesizer` needs no usage description.

### Steps

1. RED: in `TimerEngineTests`, assert that the Intervals boundary into rest returns `.transition(to: .rest, round: 1)` and the next work boundary returns `.transition(to: .work, round: 2)`. GREEN: extend the enum and fill it in `cue(from:to:)`. Fix `SoundAsset`, `WatchCuePlayer` and tests. REFACTOR: none.
2. RED: `CompositeCuePlayerTests` with two `RecordingCuePlayer` fakes. Assert play order, that `stop()` reaches both, and that a throwing first child does not stop the second. GREEN: implement the composite.
3. RED: `HapticCuePlayerTests` with a recording `HapticPlaying` fake. Assert `.countdown(3)` and `.countdown(2)` give `impact(.light)`, `.countdown(1)` gives `impact(.medium)`, `.transition` gives `impact(.heavy)`, `.completion` gives `notification(.success)`, and that `preferences.haptics == false` plays nothing. GREEN: implement the mapping.
4. RED: `SpeechCuePlayerTests` with a recording `SpeechSpeaking` fake. Assert "Rest" for `.transition(to: .rest, round: 2)`, "Round 3" for `.transition(to: .work, round: 3)` when the mode has rounds, "Work" otherwise, "Done" for `.completion`, nothing for `.countdown`, and `stopSpeaking` on `stop()`. GREEN: implement. The player needs the mode; pass `configuration.mode` through `CuePreferences` or a `setMode` call, whichever keeps the fake simple.
5. RED: in `TimerSessionTests`, assert that `cuePreferences` reaches the recording player and that turning every channel off calls `stop()`. GREEN: replace `isSoundEnabled`. Update `FrozenTimerClockTests` and both app entry points.
6. Wire the production adapters and the settings menu. Add a `LayoutTests` check that the menu stays reachable in the narrow pose. Preview adapters in `TimerPreviews.swift` must stay silent.
7. Later, if a distinct 3-2-1 pattern is wanted: move `HapticPlaying` to a Core Haptics `CHHapticEngine` with `resetHandler` and `stoppedHandler` set before `start()`, and restart the engine after `.applicationSuspended` and `.audioSessionInterrupt`.

### Verification

- Run `Scripts/verify.sh` and `swift test`.
- Haptics cannot be felt in the simulator. On an iPhone: run Intervals and confirm taps at 3-2-1, a heavier tap at each boundary and the success pattern at the end.
- On the iPhone with Music playing: confirm beeps mix, speech ducks Music for the utterance only, and Music returns to full volume.
- Set the Ring/Silent switch to silent and repeat. Then turn off Settings > Sounds & Haptics > System Haptics and repeat. Record the observed behavior; Apple does not document it.
- Turn on VoiceOver: confirm one announcement per boundary and no duplicate speech.
- On an iPad: confirm no haptics toggle and no error.
- On the watch: confirm the existing haptics and beeps are unchanged.

## Research

### Platform availability

- `UIFeedbackGenerator` subclasses: iOS 10+, UIKit only, `@MainActor`. `prepare()` reduces latency for a short period.
- `.sensoryFeedback(trigger:_:)`: iOS 17+, watchOS 10+. `.impact`, `.success` and `.warning` play only on iOS and watchOS. `.start` plays only on watchOS. The modifier reacts to view state and cannot be driven by a fake, so the generator behind a protocol is preferred.
- Core Haptics `CHHapticEngine`: iOS 13+. Apple lists iPad, iPod touch and Apple Vision Pro as devices without haptic support; check `supportsHaptics` first.
- `AVSpeechSynthesizer`: iOS 7+, watchOS 2+. With `usesApplicationAudioSession = false` "the system creates a separate audio session to automatically manage speech, interruptions, and mixing and ducking". `duckOthers` on the app session is the alternative; Apple limits ducking to a few seconds and ducking ends only at deactivation.
- `AccessibilityNotification.Announcement`: iOS 17+, watchOS 10+. Priority comes from `accessibilitySpeechAnnouncementPriority` on an `AttributedString`.
- Minimum OS is 26.0, so no availability checks are needed.

### Entitlements, capabilities and Info.plist keys

- None. Haptics, speech synthesis and accessibility notifications need no entitlement or usage description. Personal Voice would need authorization and is not used.

### App Review and policy notes

- The HIG asks apps to use system haptic patterns with their documented meaning and to let people turn haptics off. The success pattern is reserved for a completed task, which matches `.completion`.
- Ducking must be short. One or two spoken words comply.
- No review guideline applies to spoken timer cues.

### Comparable implementations

- Seconds Pro (Runloop): speaks interval names and advance warnings over the user's music, with per-interval sounds. https://www.intervaltimer.com/app
- Apple Workout app Voice Feedback: Siri announces milestones at the same moments the app plays haptic alerts; it pauses audio on headphones. https://9to5mac.com/2021/07/19/watchos-8-siri-on-apple-watch-voice-feedback-workout/
- devbyjonni/Tabata: open-source Swift 6 HIIT timer with audio cues and haptic vibration feedback. https://github.com/devbyjonni/Tabata

### Open questions

- Should speech wait for the transition tone to finish? `preUtteranceDelay` can offset it; measure on a device.
- Does `usesApplicationAudioSession = false` leave Music ducked after speech on iOS 26? Forum reports differ; verify on device.
- Does `UIFeedbackGenerator` play when the silent switch is on and when System Haptics is off? Unknown; record the device result in the plan context.

### Sources

- [Playing haptics (HIG)](https://developer.apple.com/design/human-interface-guidelines/playing-haptics)
- [UIFeedbackGenerator (Apple)](https://developer.apple.com/documentation/uikit/uifeedbackgenerator)
- [UINotificationFeedbackGenerator (Apple)](https://developer.apple.com/documentation/uikit/uinotificationfeedbackgenerator)
- [sensoryFeedback(trigger:_:) (Apple)](https://developer.apple.com/documentation/swiftui/view/sensoryfeedback(trigger:_:))
- [SensoryFeedback.start (Apple)](https://developer.apple.com/documentation/swiftui/sensoryfeedback/start)
- [Preparing your app to play haptics (Apple)](https://developer.apple.com/documentation/corehaptics/preparing-your-app-to-play-haptics)
- [AVSpeechSynthesizer (Apple)](https://developer.apple.com/documentation/avfaudio/avspeechsynthesizer)
- [usesApplicationAudioSession (Apple)](https://developer.apple.com/documentation/avfaudio/avspeechsynthesizer/usesapplicationaudiosession)
- [AVAudioSession.CategoryOptions.duckOthers (Apple)](https://developer.apple.com/documentation/avfaudio/avaudiosession/categoryoptions-swift.struct/duckothers)
- [AccessibilityNotification.Announcement (Apple)](https://developer.apple.com/documentation/accessibility/accessibilitynotification/announcement)
- [WWDC23 10036: Build accessible apps with SwiftUI and UIKit](https://developer.apple.com/videos/play/wwdc2023/10036/)
- [Apple Developer Forums: detecting the System Haptics setting](https://developer.apple.com/forums/thread/128238)
- [Apple Developer Forums: other audio stays ducked after AVSpeechSynthesizer](https://developer.apple.com/forums/thread/759553)
