# Context

## Studied

Read `docs/research/features/haptics-spoken-cues.md` completely. It records three comparable implementations from public sources (not proprietary source code):

- Seconds Pro (Runloop) public feature page: interval cues with sound and voice. https://www.intervaltimer.com/app
- Apple Workout app Voice Feedback (9to5Mac report): haptic alerts at the same moments as spoken milestones. https://9to5mac.com/2021/07/19/watchos-8-siri-on-apple-watch-voice-feedback-workout/
- devbyjonni/Tabata (open-source Swift 6 HIIT timer): audio cues plus haptic vibration feedback. https://github.com/devbyjonni/Tabata

Primary sources used for the generator choice: HIG "Playing haptics", Apple `UIFeedbackGenerator`, `UINotificationFeedbackGenerator` and Core Haptics "Preparing your app to play haptics" pages (links in the research doc).

Inspected in this repository: `FitnessTimer/Timing/TimerSession.swift`, `TimerDependencies.swift`, `TimerEngine.swift`, `FitnessTimer/Services/AudioCuePlayer.swift`, `FitnessTimer/Features/TimerTheme.swift`, `RunningWorkoutView.swift`, `WorkoutSetupView.swift`, `TimerPreviews.swift`, `FitnessTimerWatch/WatchPlatformServices.swift`, `WatchControlsView.swift`, `WatchPreviews.swift`, the unit tests and both UI test suites.

## Decisions

- Generators: UIKit `UIImpactFeedbackGenerator(style: .light)` for countdown, `UIImpactFeedbackGenerator(style: .heavy)` for transition, `UINotificationFeedbackGenerator` `.success` for completion. Reasons: the HIG asks for system patterns with their documented meaning (success = completed task); the generators need no engine lifecycle (Core Haptics needs reset/stopped handlers and restart after interruption); they respect the System Haptics setting. Core Haptics stays a later option if a custom 3-2-1 pattern is wanted. The view-less `init(style:)` is marked `API_TO_BE_DEPRECATED` in the iOS 27.2 SDK; it emits no warning. The cues come from `TimerSession`, not from a view, so `init(view:)` does not fit.
- Latency: `prepare()` is called at start/resume and when the phase reaches 4 seconds remaining (one second before countdown 3). The adapter calls `prepare()` again after each tap so the next second of the countdown is ready.
- Hardware check: `CHHapticEngine.capabilitiesForHardware().supportsHaptics` (Apple lists iPad as unsupported). The control is hidden when it is false. No device-name or idiom check.
- Channels: split players. `CuePlaying` (sound) is unchanged, so `AudioCuePlayer`, its queue/cancel behavior and its tests stay the same. `HapticPlaying` is a second injected dependency. The haptic plays before the sound call so the audio-session path cannot delay it.
- The setting is a plain stored property `isHapticsEnabled` on `TimerSession`, not persisted (another branch adds persistence).

## Implementation evidence

- RED: portable build failed because `HapticFeedback` and `HapticPlaying` did not exist. GREEN: `swift test` 52 tests pass; native unit suites 54 tests pass on iOS and watchOS.
- RED: new UI tests failed because `haptics.toggle` did not exist (iPhone and watch). GREEN: `CueControlTests` (3 tests) and `WatchWorkoutTests.testHapticsAndSoundToggleIndependently` pass.
- The iPhone Air simulator reports `supportsHaptics == false`, so the real check hides the control there (`testHapticsControlIsHiddenWithoutHapticHardware`). UI tests that need the control pass `-assumeHapticHardware`. `LayoutTests` and `PoseLayoutTests` also pass it, so the no-scroll checks include the extra button that real iPhones show.
- Setup row stacks the mode picker above the cue buttons when the content width is under 340 points or the text size is an accessibility size. The narrow-window case was not exercised by a UI test (no narrow window on the assigned simulator).
- `xcodegen generate` (2.46.0) rewrites the committed watch schemes (`version 1.7`, extra attributes). That drift exists before this change; the scheme files are not committed in this branch.
- Not verified: haptic feel on a physical iPhone, silent switch and System Haptics off, iPad without haptics hardware. Store screenshots (`Marketing/AppStore/`) were not regenerated and do not show the haptics button.
