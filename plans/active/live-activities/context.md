# Context

## Why the earlier plan was replaced (2026-11-01 review)

- Its release gate required automatic phase changes while locked, with no taps or network. It also excluded HealthKit, a server and silent audio, so no code could run at a boundary. The gate could never pass.
- It excluded physical-device checks but gated release on background behaviour, which a simulator cannot show.
- It missed `LM_SKIP_METADATA_EXTRACTION = YES` (`Configuration/Shared.xcconfig`), which blocks App Intents metadata and so `LiveActivityIntent`.
- It missed the 8-hour Live Activity limit. `WorkoutDraft.range(for:)` allows EMOM 600 s × 99 rounds (16.5 h), Intervals (600 + 600) s × 99 rounds (about 33 h), and REST has no end.
- Its notification scheduler ("fail visibly" at the 64-request limit) gives no cues at all for long Intervals workouts (up to 198 boundaries).
- Its files contradicted each other (prototype versus no prototype) and kept a dormant feature behind a gate the app does not have.

## Repository facts

- `TimerSession` gates updates and cues on `isForeground` (`beginUpdates`, `refresh`). `FitnessTimerApp` sends `scenePhase == .active` to `setForeground`, so `.inactive` also stops updates.
- `ContinuousTimerClock` measures from a process-relative origin and counts time asleep. It cannot be persisted; persistence needs a `Date` anchor.
- `AudioCuePlayer` turns on a `.playback` session with `.mixWithOthers` for each cue. Turning it on from the background needs the `audio` background mode.
- `Package.swift` compiles only `Domain`, `Persistence` and `Timing` for the macOS harness. ActivityKit and HealthKit code goes in `Services/`, `LiveActivity/` or the widget target.
- Shared timing and domain sources also build for watchOS; iOS-only files need watch membership exceptions.
- No App Intents, ActivityKit, HealthKit or UserNotifications code exists. The app has no settings screen; sound and haptics toggles are in `RunningWorkoutView`.
- `WorkoutStore` is a key-value protocol with typed accessors and `WorkoutStoreKey` cases; add `runningSession` there.

## Platform evidence

- Installed iOS 27.2 SDK, `ActivityKit` swiftinterface: `request(...)`, `request(...start: Date)` (iOS 26, scheduled start), `update(_:alertConfiguration:timestamp:)`, `end(_:dismissalPolicy:)`. No scheduled content updates. `ActivityStyle`: `.standard`, `.transient`.
- Installed SDK, `HKWorkoutSession.h`: `initWithHealthStore:configuration:error:` is `API_AVAILABLE(ios(26.0))`; `associatedWorkoutBuilder` is iOS 26.0. The app's minimum is iOS 26.0.
- Apple sample "Building a workout app for iPhone and iPad" (iOS 26, WWDC25 322), downloaded and read: `WorkoutManager.startWorkoutTimer()` runs a 1-second in-app `Timer` that calls `activity.update(...)` during the session; Info.plist has `NSSupportsLiveActivities` and `UIBackgroundModes = [processing]`; entitlements have HealthKit and Siri; the app delegate handles `shouldHandleActiveWorkoutRecovery`. This shows that an iPhone workout session keeps the app running while locked. It does not prove cue timing or audio; that needs a device.
- Apple, "Running workout sessions" (written for watchOS): "When your app has an active workout session, it continues to run in the background." "If your app plays audio or provides haptic feedback during the workout session, you must also add the Audio background mode." Excess background CPU can lead to suspension.
- WWDC25 322: the iPhone will usually lock during a workout; a first-session prompt grants workout data access while locked; Live Activities are recommended; the system relaunches the app after a crash and restores the session.
- Simulator runtimes installed: iOS 26.5, iOS 27.2, watchOS 27.2. The physical 15 Pro Max was offline during the earlier review.

## Implementations studied

- Apple, "Building a workout app for iPhone and iPad": read the Live Activity, widget view model, workout manager, app delegate, Info.plist and entitlements.
- Earlier research (`docs/research/features/live-activities.md`) recorded Emoji Rangers (Apple), GymTimerPro and angelf4/pomodoro-timer. They were not read again in this review; read them completely before slice 1.

## Sources

- https://developer.apple.com/documentation/healthkit/building-a-workout-app-for-iphone-and-ipad
- https://developer.apple.com/documentation/healthkit/running-workout-sessions
- https://developer.apple.com/videos/play/wwdc2025/322/
- https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities
- https://developer.apple.com/documentation/appintents/liveactivityintent
- https://developer.apple.com/design/human-interface-guidelines/live-activities

## Documents to update when slices ship

- `docs/research/features/live-activities.md`: status, stale design, no-alerts rule (slice 1).
- `docs/research/features/healthkit-workout-session.md`, `AGENTS.md` (watch line stays; add the iPhone recording rule), `README.md` (slice 4).
- `docs/research/features/app-intents-siri.md`: the build setting and the Pause/Resume intents (slice 3).
