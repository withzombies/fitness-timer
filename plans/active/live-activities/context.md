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

## Slice 1 simulator evidence (iPhone 17 Pro, iOS 26.5, real clock, 2026-11-01)

Checked with a temporary UI test that started Intervals 30/30 × 5, left the app and saved screenshots; the test was not committed.

- Compact island: mode symbol and workout countdown, moving. Expanded: "Work 0:22", Round 1 of 5, "Time remaining 4:22"; both clocks moved together and 240 s apart, as expected.
- After the first boundary with the app suspended: the system did not redraw the card at its stale date. The first design therefore showed "Work" in orange as if current. Redesigned: the phase line now reads "Work 0:00", and the workout clock stays right (3:54).
- Returning to the app updated the card to Rest at once.
- `Text(timerInterval:pauseTime:)` did not stop at the pause time on the card (4:23 → 4:17 → 4:12 while paused). Paused clocks are now plain text from `WorkoutActivityDisplay.Clock.seconds(at:)`; they held at 4:25.
- An unbounded `Text(timerInterval:)` (`fixedSize()` or an infinite frame) made the whole card draw nothing. Every timer now has a bounded width.
- The locked simulator renders the Always-On display: timers show minutes and "--". The minutes did not match the unlocked clocks (for example "2:--" where about 4:1x was due). Not resolved; check on a physical iPhone. The phase countdown is hidden while `isLuminanceReduced`.
- The first request shows the system "Allow Live Activities from FIT TMR?" prompt on the Lock Screen.
- Not checked: StandBy, the Watch Smart Stack copy, CarPlay `.small`, landscape limited width, larger accessibility text, other languages on the card, the 5-minute completion summary, iOS 27.2.

## Physical iPhone evidence (TestFlight 1.0.0 (88), owner's device, 2026-11-01)

- REST, 15 s recovery, Always-On display: the Lock Screen card and the Dynamic Island counted down to 0:00 and never showed Work; the app had moved on correctly. The device does not redraw the card at its stale date either. Fixed in `fe66e98`: REST clocks hand over by themselves.
- The Always-On display showed seconds; the simulator's "minutes and --" view is a simulator artifact, so the phase countdown is shown there again.
- The REST pause-circle symbol read as a paused workout; the island now uses a dumbbell.
- Owner wants the Intervals island to show the interval countdown, not the workout total, and phase colours on the island clock. Both show phase state, which goes out of date at the next boundary while the app is suspended; they need background runtime (slice 4) to stay right.

## Background-run experiment on the iPhone (internal TestFlight 1.0.0 (94), 2026-11-01)

- Intervals, phone locked and on Silent: our Lock Screen card showed "Rest 0:24 · Round 1 of 5 · Time remaining 2:34" in blue, so the app ran in the background and updated the card after the work phase ended. The island showed the blue rest countdown.
- The system's continued-processing card is a second, translucent Lock Screen card: app icon, our title ("INTERVALS") and subtitle ("Rest"), and a circular progress ring with a stop button. It cannot be styled or hidden.
- With two activities the Dynamic Island shows both minimal presentations: ours inside the island (the clock), the system's as a detached circle with the app icon. Our compact presentation is not shown while the run lasts.
- REST, locked: the card moved from "Rest · Work 0:00 · 0:10" to "Work 0:25" while away, and the system card followed ("REST / Rest", then "REST / Work").
- After a locked Intervals workout the app showed "Sound unavailable. The visual timer is still running." A cue failed in the background, and `AudioCuePlayer` kept the error, so every later cue failed too. Owner asked to remove the message; failed cues are now skipped one at a time. Probable cause, unconfirmed: the player deactivates the audio session after each cue, and iOS may refuse to reactivate it in the background.
- Still to check: a full 20-minute workout with music, whether cues sound while locked, whether REST progress is treated as stalled, the stop button, battery.

## Audio keep-alive on the iPhone (device log, 2026-11-02)

From `log collect --device` of a run started from Xcode (process 34915, Intervals 10 s / 30 s):

- 10:03:34 start; audiomxd held a playing, mixable media session with a RunningBoard assertion. 10:03:39 background. The app stayed `running-active` (not suspended) until the owner returned at 10:04:21, so the silent audio kept the process alive past the 30 s background task.
- 10:03:47 work-to-rest update: accepted (`liveactivitiesd` published it; SpringBoard "Activity did update"). The background task was still open.
- 10:04:17 rest-to-work update: the app sent it on time, and `liveactivitiesd` refused it: "Process is only playing background media so is forbidden to update activity", "Client is not permitted to update activity". 10:04:27 (foreground again): "Foreground process is permitted to update activity".
- Conclusion: iOS forbids Live Activity updates from an app whose only background reason is media playback. The audio keep-alive can keep cues playing, but it cannot keep the card current. The continued-processing run (build 94) did update the card while locked.
- `Logger.info` lines are not stored on the device, so `log collect` lacked the app's own diagnostics; use `.notice`.
- Swiping the app away left its Live Activity on the Lock Screen; it is ended only at the next launch.

## HealthKit workout session on the iPhone (device log, 2026-11-02, Debug build of `0e33f0f`, no debugger)

Intervals 10 s / 30 s × 5, phone locked; the owner reported the experience felt good.

- 10:33:34 keep-alive began; 10:33:35 audio held with silence; 10:33:37 workout session started (state prepared -> running) and the background bridge ended.
- Every Live Activity update while away was accepted: nine between 10:33:47 and 10:36:17, each "Process is doing more than playing background media so is permitted to update activity".
- 10:36:27 the workout completed, the keep-alive ended and the audio was released; 10:36:49 iOS suspended the app.
- Nothing was saved to Health: no workout builder exists, and healthd shows no saved workout or samples.
- healthd still starts a Core Motion workout ("Calisthenics, Indoor", "Workout Overview") during the session and, at the end, sends a `BMHealthWorkout` event (high-intensity interval training, indoor) to Biome, the on-device activity history behind Siri and Journal suggestions. Trainers may see workout-based suggestions outside Health.
- Still to check: Health and Fitness show nothing, Journal or Siri suggestions, declining the Health prompt, a call mid-workout, a paired watch, battery, a long workout with music.
- `2bc3f05` on the iPhone: swiping the app away during a workout removes the Live Activity (owner confirmed). The launch sheet for Health access was checked only in the simulator; the owner's phone had already granted access.

## Slice 1 verification

- `swiftformat --lint .`, `swiftlint lint --strict`, 159 Swift package tests and 96 script tests pass.
- `Scripts/verify.sh` with `SIMULATOR_ID` = iPhone 18 Pro (iOS 27.2) and `WATCH_SIMULATOR_ID` = Fitness Timer Watch Verification: Debug and Release builds pass; watch unit and UI tests pass; every iOS test passes except `PersistenceTests.testSetupAndSoundSurviveRelaunch`.
- That test is flaky on `main` too: on base `35d1068` it failed 2 of 4 runs in a row (47 and 48 seconds instead of 45 and 50); on this branch it failed in most runs. The duration wheel stops one to two rows from the target. It is not caused by the Live Activity; it needs its own fix.
- The default `SIMULATOR_NAME` "iPhone 17 Pro" exists here only on iOS 26.5, where the iOS 27 TV help section is absent, so `HelpLinksTests` fails there on any branch. Use an iOS 27.2 iPhone.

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
