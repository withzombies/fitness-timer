# HealthKit workout session

This feature records an EMOM, AMRAP or Intervals session as a workout in Apple Health. On Apple Watch an `HKWorkoutSession` also keeps the app alive when the wrist goes down. This removes the current foreground-only limit of the watch app. It changes a stated product constraint (AGENTS.md: "no HealthKit session or extended runtime is requested"), adds a privacy surface, and makes the app subject to App Review health rules. Recommendation: **Needs product decision**.

## What

- An opt-in "Record as workout" switch on the setup screen for EMOM, AMRAP and Intervals. Rest mode never records.
- On watchOS 26: `HKWorkoutSession` + `HKLiveWorkoutBuilder`. The session collects heart rate and active energy. The builder saves one `HKWorkout` and credits the Activity rings.
- On iOS 26: the same session API runs on iPhone. `HKLiveWorkoutBuilder` is available on iOS 26.0+. iPhone has no heart-rate sensor; a paired Bluetooth heart-rate sensor can supply it.
- Work and rest phases are recorded as `HKWorkoutActivity` segments (iOS 16+/watchOS 9+).

## Why

- Users of interval timers expect the session to show in Health and in the rings. The comparable "Seconds" watch app saves workouts to Health automatically.
- A workout session is the only supported way to keep a watch app running between wrist raises for a long interval set. `WKExtendedRuntimeSession` does not fit: self-care is 10 minutes frontmost, mindfulness is 1 hour frontmost, physical therapy is 1 hour background, and none turns on heart-rate collection.
- The HIG says watchOS shows the app between wrist raises during an active workout session. That matches a gym timer.

## Why not

- It changes README and AGENTS.md constraints. It needs a documented product decision.
- App Review Guideline 2.5.1 requires HealthKit "for health and fitness purposes". Guideline 5.1.3 forbids false or inaccurate data in HealthKit. Apple DTS told a developer (thread 780220) that a long session which only wants background runtime is not a valid use and that saved workouts always affect the rings.
- Rest mode is open-ended counting between lifting sets. Recording it as exercise would write inaccurate exercise minutes. It must not record.
- Apple Watch runs one workout session at a time. Starting a workout in another app ends ours.
- Mirroring to iPhone (`startMirroringToCompanionDevice`) would make the phone and watch sessions related. Today the watch session is independent, there is no App Group, and the docs must not imply sync. Mirroring is out of scope for a first version.
- Battery use rises. Unit tests cannot use HealthKit, so the real path needs device checks.

## How

### Changes to this repository

- `FitnessTimer.xcodeproj/project.pbxproj`: add checked-in entitlements to `FitnessTimerWatch` (and `FitnessTimer` if iPhone recording is chosen) with `com.apple.developer.healthkit: true`. Create `Configuration/FitnessTimerWatch.entitlements` (new) and set the watch target’s `CODE_SIGN_ENTITLEMENTS`. Add the checked-in app Info.plist keys `NSHealthShareUsageDescription` and `NSHealthUpdateUsageDescription` to both targets. Add `WKBackgroundModes: [workout-processing]` to the watch target. Unknown; confirm the exact background-mode value in Xcode's Capabilities pane before committing. Background delivery (`com.apple.developer.healthkit.background-delivery`) is not needed; the app does not observe Health changes.
- `FitnessTimer/Timing/TimerDependencies.swift`: add `@MainActor protocol WorkoutRecording` with `begin(_ configuration: WorkoutConfiguration, activity: HKWorkoutActivityType) async throws`, `markPhase(_ phase: TimerPhase, at: Date)`, `pause()`, `resume()`, `finish() async throws`, `discard()`. Add `struct NoWorkoutRecorder: WorkoutRecording` as the default.
- `FitnessTimer/Domain/WorkoutRecordingPlan.swift` (new): pure `Sendable` value. Maps `WorkoutMode` to a default `HKWorkoutActivityType` and says if a mode may record. Keep HealthKit imports out of Domain; store the raw activity type as an enum of our own.
- `FitnessTimer/Timing/TimerSession.swift`: accept `recorder: any WorkoutRecording` in `init`. Add `start(_:recordAsWorkout:)`. Call the recorder on start, pause, resume, phase change and completion. Ignore the recorder in Rest mode.
- `FitnessTimerWatch/HealthKitWorkoutRecorder.swift` (new) and `FitnessTimer/Services/HealthKitWorkoutRecorder.swift` (new): `@MainActor final class` that owns `HKHealthStore`, `HKWorkoutSession` and `HKLiveWorkoutBuilder`. Delegate callbacks are `nonisolated`; hop to the main actor with `Task { @MainActor in ... }`. Do not use `@unchecked Sendable`.
- `FitnessTimerWatch/FitnessTimerWatchApp.swift` and `FitnessTimer/App/FitnessTimerApp.swift`: inject the real recorder. `FitnessTimer/Features/TimerPreviews.swift` and `FitnessTimerWatch/WatchPreviews.swift`: inject `NoWorkoutRecorder`.
- `FitnessTimer/Features/WorkoutSetupView.swift` and `FitnessTimerWatch/WatchControlsView.swift`: add the "Record as workout" toggle and an activity picker (HIIT, Functional Strength, Traditional Strength, Cross Training). Hide both in Rest mode.
- `README.md`, `AGENTS.md`: update the foreground-only and no-HealthKit statements.

### Steps

1. RED: in `FitnessTimerTests/WorkoutConfigurationTests.swift` or a new `WorkoutRecordingPlanTests.swift`, assert `WorkoutRecordingPlan(mode: .rest).canRecord == false` and that EMOM defaults to functional strength, Intervals to HIIT. GREEN: add the Domain type. REFACTOR: none.
2. RED: in `FitnessTimerTests/TimerSessionTests.swift`, add `FakeWorkoutRecorder` that logs calls. Assert `start(config, recordAsWorkout: true)` calls `begin` once, a work-to-rest boundary calls `markPhase`, `pause()`/`resume()` forward, and completion calls `finish`. Assert Rest mode never calls the recorder. Use the existing fake clock; do not wait for time.
3. GREEN: extend `TimerSession`. Keep time derivation unchanged.
4. RED: assert the setup view hides the toggle for Rest (extend `WorkoutPresentationTests.swift` if it exposes presentation state; otherwise add a UI test in `FitnessTimerUITests/LayoutTests.swift`). GREEN: add the toggle.
5. Implement `HealthKitWorkoutRecorder`: request authorization for heart rate and active energy, `prepare()`, `startActivity(with:)`, `beginCollection`, `beginNewActivity(configuration:date:metadata:)` / `endCurrentActivity(on:)` per phase, `stopActivity(with:)`, `endCollection`, `finishWorkout`, then `end()`. Discard the workout if the user resets before the first work phase ends (HIG: discard very brief sessions).
6. Update FitnessTimer.xcodeproj/project.pbxproj, entitlements and usage strings. Commit each step green with zero warnings.

### Verification

- `Scripts/verify.sh` with both runtimes. Unit tests use fakes only.
- Watch simulator: HealthKit prompts work; wrist-down cannot be simulated. On a physical watch: start a 10-round EMOM, lower the wrist, check that cues still play, raise the wrist, check the app returns with correct time, and check the workout in Health and the rings.
- iPhone device: lock the phone during a session and check the lock-access prompt and the saved workout. Simulators cannot test heart-rate sensors.
- Confirm Rest mode writes nothing to Health.

## Research

### Platform availability

- `HKWorkoutSession`: watchOS 2.0+; iOS 17.0+ as a mirrored session; primary sessions on iPhone and iPad arrive with the WWDC25 update (`HKLiveWorkoutBuilder` is iOS 26.0+).
- States (`HKWorkoutSessionState`): `notStarted`, `prepared`, `running`, `paused`, `stopped`, `ended`.
- `HKWorkoutActivity` and `beginNewActivity`/`endCurrentActivity`: iOS 16+/watchOS 9+.
- `startMirroringToCompanionDevice`: watchOS 10+. HealthKit launches the iPhone app in the background; it has about 10 seconds to call the start handler.
- iPhone differences (WWDC25 322): no heart-rate sensor; heart rate from a Bluetooth GATT sensor; a one-time prompt grants access while locked; Live Activities and Siri intents are optional; the system restores the session after a crash.

### Entitlements, capabilities and Info.plist keys

- `com.apple.developer.healthkit` (HealthKit capability) on each target that uses HealthKit.
- `NSHealthShareUsageDescription` and `NSHealthUpdateUsageDescription`; App Store requires both when reading and writing.
- watchOS Background Modes: workout processing. Unknown; check the exact plist value in Xcode.
- Not needed: background delivery, App Groups.

### App Review and policy notes

- 2.5.1: HealthKit must serve health and fitness purposes and integrate with the Health app.
- 5.1.3: no false or inaccurate data; disclose the data collected; no health data in iCloud.
- 5.2.5: do not draw Activity rings in a way that resembles the Activity control.
- Forums: DTS says a workout session used only for runtime is not valid, and any saved workout affects the rings (thread 780220). A watch extension was rejected over ring behaviour (thread 93703).

### Comparable implementations

- Apple sample "Build a workout app for Apple Watch" (WWDC21 10009): session plus live builder, metrics, summary. https://developer.apple.com/documentation/healthkit/build-a-workout-app-for-apple-watch
- Seconds for Apple Watch: independent watch timer that records to Health and keeps running in the background; one session at a time. https://www.intervaltimer.com/help/guides/apple-watch
- evandeaubl/IntervalTimer (MIT, archived): SwiftUI watch interval timer without HealthKit; shows the foreground-only baseline. https://github.com/evandeaubl/IntervalTimer

### Open questions

- Which activity types to offer, and whether rest segments use the same type or `.preparationAndRecovery`.
- Should iPhone recording ship, or watch only?
- Does "Record as workout" default on or off? Off matches the opt-in policy.
- How to word the README so phone and watch stay independent.

### Sources

- [HKWorkoutSession](https://developer.apple.com/documentation/healthkit/hkworkoutsession)
- [HKWorkoutSessionState](https://developer.apple.com/documentation/healthkit/hkworkoutsessionstate)
- [HKLiveWorkoutBuilder](https://developer.apple.com/documentation/healthkit/hkliveworkoutbuilder)
- [HKWorkoutActivity](https://developer.apple.com/documentation/healthkit/hkworkoutactivity)
- [HKWorkoutActivityType](https://developer.apple.com/documentation/healthkit/hkworkoutactivitytype)
- [WWDC25 322: Track workouts with HealthKit on iOS and iPadOS](https://developer.apple.com/videos/play/wwdc2025/322) (transcript via [nonstrict](https://nonstrict.eu/wwdcindex/wwdc2025/322/))
- [WWDC23 10023: Build a multi-device workout app](https://nonstrict.eu/wwdcindex/wwdc2023/10023/)
- [Using extended runtime sessions](https://developer.apple.com/documentation/watchkit/using-extended-runtime-sessions)
- [Configuring HealthKit access](https://developer.apple.com/documentation/xcode/configuring-healthkit-access)
- [HealthKit entitlement](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.healthkit)
- [HIG: Workouts](https://developer.apple.com/design/human-interface-guidelines/workouts)
- [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Forum: HKWorkoutSession without affecting activity rings](https://developer.apple.com/forums/thread/780220)
- [Forum: Extended runtime vs HKWorkoutSession](https://origin-devforums.apple.com/forums/thread/773305)
