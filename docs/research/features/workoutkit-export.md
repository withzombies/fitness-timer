# WorkoutKit export

This feature sends an EMOM, AMRAP or Intervals configuration to Apple's Workout app on Apple Watch with WorkoutKit (iOS 17+/watchOS 10+). The user previews the plan in a system sheet and can schedule it. The Workout app then runs the intervals with its own cues and records the workout to Health. FIT TMR does not need HealthKit for this. The value is moderate: watchOS 26 already lets users build custom workouts on iPhone, and the export loses the 3-second preparation and the exact cue design. Recommendation: **Do later, moderate value**.

## What

- A "Send to Workout app" button on the iOS setup screen.
- The configuration becomes a `CustomWorkout` made of `IntervalBlock` values with `IntervalStep(.work, ...)` and `IntervalStep(.recovery, ...)` steps and `WorkoutGoal.time(seconds, .seconds)` goals.
- The plan is wrapped in `WorkoutPlan(.custom(workout), id: UUID())` and shown with the SwiftUI `.workoutPreview(_:isPresented:)` sheet.
- Optional: `WorkoutScheduler.shared.schedule(plan, at: dateComponents)` after `requestAuthorization()` returns `.authorized`.
- Rest mode has no export.

## Why

- Users who already track with the Workout app get heart rate, rings and history without FIT TMR adding HealthKit.
- No entitlement and no Info.plist key is documented. Only a WorkoutKit authorization prompt appears for scheduling.
- The mapping is pure and testable. It reuses `WorkoutConfiguration` and the phase list that `TimerEngine` already knows.
- TrainingPeaks and similar services use the same route instead of building a watch runner.

## Why not

- watchOS 26 and iOS 26 added a custom-workout builder in the iPhone Fitness app. Users can build intervals there without FIT TMR.
- The Workout app does not have FIT TMR's 3-second preparation phase, its 3-2-1 beeps, or its ending after the last work interval. The exported plan is similar, not identical.
- WorkoutKit cannot read back heart rate or per-interval results. `scheduledWorkouts` only reports the date and the completion state. Health data stays in HealthKit.
- Scheduling needs a paired Apple Watch. `WorkoutScheduler.isSupported` is false otherwise.
- The preview needs watchOS 11+ for the modifier on watch. On iPhone it runs in a separate process over the app.

## How

### Changes to this repository

- `FitnessTimer/Domain/WorkoutExportPlan.swift` (new): pure `Sendable` type. Input `WorkoutConfiguration`. Output a list of blocks: `(workSeconds, restSeconds?, iterations)`. Return `nil` for Rest mode. No WorkoutKit import; the macOS `swift test` run must keep compiling.
- `FitnessTimer/Services/WorkoutKitExporter.swift` (new): `@MainActor` adapter behind `protocol WorkoutExporting` with `makePlan(_:) throws -> WorkoutPlan` and `schedule(_:at:) async -> ScheduleResult`. Converts `WorkoutExportPlan` to `CustomWorkout(activity: .highIntensityIntervalTraining, location: .indoor, displayName:, warmup: nil, blocks:, cooldown: nil)`. Check `CustomWorkout.supportsActivity` and `supportsGoal` first.
- `FitnessTimer/Features/WorkoutSetupView.swift`: add the button, `@State private var isPreviewPresented`, and `.workoutPreview(plan, isPresented: $isPreviewPresented)`. Hide the button for Rest mode and when the draft is invalid.
- `FitnessTimer/App/FitnessTimerApp.swift`: inject the real exporter. `FitnessTimer/Features/TimerPreviews.swift`: inject a fake that never calls WorkoutKit.
- `FitnessTimer.xcodeproj/project.pbxproj`: no new target, entitlement or key is known. Unknown; check the WorkoutKit authorization prompt text on a device, and check whether iOS 26 requires a usage string.
- `FitnessTimerWatch`: no change. The watch app does not host the export.

### Steps

1. RED: add `FitnessTimerTests/WorkoutExportPlanTests.swift` (new). Assert EMOM 60 s x 10 gives one block with one work step of 60 s and 10 iterations and no recovery. Assert Intervals 40/20 x 8 gives a block of work 40 and recovery 20 with 7 iterations plus a final work-only block, so the plan ends on work like `TimerEngine`. Assert AMRAP 600 s gives one work step of 600 s with 1 iteration. Assert Rest returns `nil`.
2. GREEN: implement `WorkoutExportPlan`. REFACTOR: derive seconds from `WorkoutConfiguration` fields only.
3. RED: in `FitnessTimerTests/WorkoutPresentationTests.swift`, assert the setup presentation exposes `canExport == false` for Rest and `true` for a valid EMOM draft. GREEN: add the flag next to the existing draft validation.
4. RED (iOS target only): `WorkoutKitExporterTests.swift` (new) asserts `makePlan` produces a `CustomWorkout` whose `blocks.count` and `iterations` match the export plan. GREEN: write the adapter. Mark the test `@MainActor`.
5. Add the button and the preview sheet. Add a UI test in `FitnessTimerUITests/LayoutTests.swift` that the button exists for EMOM and is absent for Rest.
6. Optional later commit: scheduling with `requestAuthorization()`, `schedule(_:at:)`, and a list from `scheduledWorkouts` with `remove(_:at:)`.

### Verification

- `Scripts/verify.sh`; `swift test` on macOS still passes because Domain has no WorkoutKit import.
- iPhone simulator: the preview sheet opens. Scheduling cannot be verified without a paired watch; Apple's sample needs an iPhone on iOS 18+ and a watch on watchOS 11+.
- Device: schedule an Intervals plan, open the Workout app on the watch, confirm the plan appears at the top of the list, run it, and confirm `scheduledWorkouts` reports completion after a refresh.
- Confirm Rest mode shows no export control.

## Research

### Platform availability

- `WorkoutKit`, `CustomWorkout`, `IntervalBlock(steps:iterations:)`, `IntervalStep(_:goal:alert:)`, `WorkoutGoal` (`.open`, `.time`, `.distance`, `.energy`), `WorkoutPlan(_:id:)`, `WorkoutScheduler`: iOS 17.0+, iPadOS 17.0+, watchOS 10.0+.
- `View.workoutPreview(_:isPresented:)`: iOS 17.0+, watchOS 11.0+.
- `WorkoutScheduler`: `shared`, `isSupported`, `requestAuthorization() async -> AuthorizationState` (`authorized`, `denied`, `notDetermined`, `restricted`), `schedule(_:at:)`, `scheduledWorkouts`, `maxAllowedScheduledWorkoutCount`, `markComplete(_:at:)`, `remove(_:at:)`, `removeAllWorkouts()`.
- `WorkoutPlan.openInWorkoutApp()` opens the plan directly on the watch. `dataRepresentation` exports a file.
- Users see scheduled plans for the previous and next seven days in the Workout app.

### Entitlements, capabilities and Info.plist keys

- None documented. The framework page says only that scheduling needs the user's permission through `requestAuthorization()`.
- `LM_SKIP_METADATA_EXTRACTION` in `Configuration/Shared.xcconfig` is unaffected; no App Intents are added.

### App Review and policy notes

- WorkoutKit writes no health data, so Guideline 5.1.3 does not apply to this feature by itself.
- Guideline 2.5.1 still applies: use the framework for its intended purpose and describe the integration in the App Store text.
- Do not claim phone-to-watch sync of FIT TMR sessions. The export sends a plan to Apple's Workout app; FIT TMR does not see the result.

### Comparable implementations

- Apple sample "Customizing workouts with WorkoutKit" (WWDC23 10016, WWDC24 10084): builds, previews and schedules custom workouts; shows completion check marks. https://developer.apple.com/documentation/workoutkit/customizing-workouts-with-workoutkit
- TrainingPeaks: pushes structured bike and run workouts into the Workout app since December 2023; only structured workouts sync. https://help.trainingpeaks.com/hc/en-us/articles/48096960116749-TrainingPeaks-and-Apple-Watch
- flutter_workoutkit (Apache-2.0): a plugin that maps warm-up, work/recovery blocks and cool-down to `CustomWorkout` and schedules them. https://pub.dev/packages/flutter_workoutkit

### Open questions

- Which `HKWorkoutActivityType` to use per mode; `.highIntensityIntervalTraining` for Intervals and `.functionalStrengthTraining` for EMOM are candidates. `supportsGoal` must be checked per type.
- Should AMRAP export a timed step or an `.open` step? Timed matches the app.
- Does iOS 26 show a usage string for the scheduler prompt? Unknown; check on a device.
- Should the export live on the watch too? The watch can call `openInWorkoutApp()`, but the setup flow is on the phone.

### Sources

- [WorkoutKit framework](https://developer.apple.com/documentation/workoutkit)
- [CustomWorkout](https://developer.apple.com/documentation/workoutkit/customworkout)
- [IntervalBlock](https://developer.apple.com/documentation/workoutkit/intervalblock)
- [IntervalStep](https://developer.apple.com/documentation/workoutkit/intervalstep)
- [WorkoutGoal](https://developer.apple.com/documentation/workoutkit/workoutgoal)
- [WorkoutPlan](https://developer.apple.com/documentation/workoutkit/workoutplan)
- [WorkoutScheduler](https://developer.apple.com/documentation/workoutkit/workoutscheduler)
- [workoutPreview(_:isPresented:)](https://developer.apple.com/documentation/swiftui/view/workoutpreview(_:ispresented:))
- [WWDC23 10016: Build custom workouts with WorkoutKit](https://developer.apple.com/videos/play/wwdc2023/10016) (notes via [wwdcnotes](https://wwdcnotes.com/documentation/wwdc23-10016-build-custom-workouts-with-workoutkit/))
- [DC Rainmaker: Apple Watch workout builder in iOS 26/watchOS 26](https://www.dcrainmaker.com/2025/09/apple-watch-workout-builder-ios26-watchos26.html)
- [Forum: removing scheduled WorkoutKit workouts](https://origin-devforums.apple.com/forums/tags/wwdc2023-10016)
