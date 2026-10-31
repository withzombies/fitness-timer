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
