# WorkoutKit export

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Do later | iPhone (with a paired Apple Watch) | Medium | — | None |

## Executive summary

An athlete sets up "Intervals 40/20 × 8" in FIT TMR on the iPhone and taps "Send to Workout app". A system sheet shows the plan, and with one more tap it is on their Apple Watch. They run it in Apple's Workout app, which records heart rate, rings and history in Apple Health.

Some athletes track every session in Apple's Workout app. Today they must build the same intervals a second time in Apple's Fitness app or on the watch, or give up the Health record. This export saves that work. FIT TMR itself does not ask for Health access and does not run anything in the background, so the app's product rules do not change.

We recommend this for later, with moderate value. The work is about a week: a pure conversion from a FIT TMR setup to Apple's workout format, one button and the system sheet. The open decision: also offer scheduling for a date, which needs one more permission prompt.

The largest limit is fidelity. Apple's Workout app runs the plan with its own alerts. It has no FIT TMR 3-second lead-in and no 3-2-1 beeps, and REST mode cannot be exported. Since watchOS 26 and iOS 26, people can also build custom interval workouts in Apple's Fitness app without FIT TMR.

## Design guidance

- **Where it appears.** iPhone setup screen, in the setup toolbar next to the presets button, as a "Send to Workout app" button with the system "applewatch" symbol. Also, later, as a row action for a preset in the Presets list. Not on iPad, not on Apple Watch, and not during a workout.
- **States.**
  - Before start (valid EMOM, AMRAP or Intervals setup, paired watch): the button is on. A tap opens the system preview sheet. The sheet has Apple's own buttons; FIT TMR adds nothing to it.
  - Invalid setup: the button is off, as Start is.
  - REST mode: no button. REST is open-ended work, and the Workout app needs fixed steps.
  - No paired Apple Watch, or iPad: hide the button. If we keep it visible for discovery, show "Needs a paired Apple Watch" and no action.
  - Scheduling denied (later version only): show "Workout app access is off" under the schedule control; the preview still works.
  - Running, paused, finished: the button is not shown; setup is not on screen. The Workout app owns the sent workout from then on. FIT TMR never shows its result.
- **Copy.** Verb first. All new strings are drafts and need a reviewed translation in the String Catalog. Use Apple's localized name of the Workout app in each language (check each one against the current iOS release):

| English | de | es | fr | it | ja | ko | pt-BR | ru | zh-Hans | zh-Hant |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Send to Workout app | An Training-App senden | Enviar a la app Entreno | Envoyer vers l’app Exercice | Invia all’app Allenamento | ワークアウトAppに送信 | 운동 앱으로 보내기 | Enviar para o app Treino | Отправить в «Тренировку» | 发送到“体能训练”App | 傳送到「體能訓練」App |
| Needs a paired Apple Watch | Benötigt eine gekoppelte Apple Watch | Requiere un Apple Watch enlazado | Nécessite une Apple Watch jumelée | Richiede un Apple Watch abbinato | ペアリングされたApple Watchが必要です | 페어링된 Apple Watch 필요 | Requer um Apple Watch emparelhado | Нужны сопряжённые Apple Watch | 需要已配对的 Apple Watch | 需要已配對的 Apple Watch |
| The Workout app uses its own alerts. | Die Training-App nutzt eigene Hinweise. | Entreno usa sus propios avisos. | Exercice utilise ses propres alertes. | Allenamento usa i propri avvisi. | ワークアウトAppは独自の通知を使います。 | 운동 앱은 자체 알림을 사용합니다. | O Treino usa os próprios alertas. | «Тренировка» использует свои сигналы. | “体能训练”使用自己的提醒。 | 「體能訓練」使用自己的提醒。 |

  The workout name in the plan is the preset name, or the mode and structure ("EMOM 10 × 1:00") from the existing summary text.
- **Visual language.** The button follows the existing setup toolbar buttons: chalk `#F4F2EE` symbol on the near-black `#0B0B0C` background, at least 44 points. Orange `#FF6B1A` stays for START, so the export button must not look like a second Start. The system sheet keeps Apple's look; do not restyle it.
- **Accessibility.** VoiceOver label "Send to Workout app", hint "Opens a preview to add this workout to Apple Watch". The note line scales with Dynamic Type and wraps; the toolbar must stay reachable in narrow windows and with large text (the existing layout tests check the toolbar).
- **iPhone, iPad and Apple Watch.** iPhone only. iPad cannot pair an Apple Watch. The watch app keeps its own timer; a watch "open in Workout app" action is a later question.
- **What not to do.** Do not call this "sync". Do not show heart rate or results; FIT TMR cannot read them. Do not export REST mode as a fake fixed workout. Do not claim that the Workout app plays FIT TMR's cues.
- **Human Interface Guidelines:** [Workouts](https://developer.apple.com/design/human-interface-guidelines/workouts).

## Background

### What this feature enables

- An athlete who closes the Exercise ring every day sets up "EMOM 12 × 1:00" in FIT TMR the night before. They send it to the Workout app. At the gym they start it on the watch, and Health records it with heart rate.
- A coach writes "Intervals 40/20 × 8" for a class. Athletes with an Apple Watch send the same plan to their watches from FIT TMR in a few taps, instead of building it in the Fitness app.
- An athlete who prefers FIT TMR's large clock on the phone still runs the workout there. A friend who wants the Health record runs the exported copy on the watch.

**How the Apple technology works.** WorkoutKit lets an iPhone app describe a structured workout and hand it to Apple's Workout app on the watch. A *custom workout* holds *blocks*. Each block holds *steps* (work or recovery) with a *goal*, such as a time, and repeats a number of times. The app wraps the workout in a *plan*. A system sheet shows the plan, and the person can add it to the watch from there. The app can also *schedule* plans for a date after the person grants permission; this needs a paired Apple Watch. The Workout app then runs the plan with its own alerts and saves the workout to Health. The exporting app needs no Health permission and cannot read the results back.

### How other apps do it

- **TrainingPeaks (training plans).** The5krunner describes how TrainingPeaks structured workouts run inside Apple's Workout app, with no TrainingPeaks app on the watch: the Workout app offers the planned session, cues steps with "W" (work next) and "R" (rest next), and completed workouts sync back through Health. At the time of that review only run and ride workouts were supported, not strength. TrainingPeaks' help page (summarised in search results; the page refused our request) says only structured workouts sync and that seven days are sent by default. *What works:* no second watch app; Apple's runner does the work. *Avoid:* expecting strength or CrossFit formats to look rich in the Workout app; the step display is plain.
- **RunKit (running workouts).** Its App Store page says "Build your interval workout on iPhone, run it on Apple Watch", "Your workout waits in the Workout app: just press start", using "Apple's native workout engine, with all its metrics and alerts". It supports warm-up, cool-down and many interval blocks, by time or distance. Scheduling to the watch is a paid feature. *What works:* a clear promise of what runs where. *Copy:* say plainly that the Workout app runs the workout.
- **Apple Fitness custom workout builder (iOS 26 and watchOS 26).** DC Rainmaker describes the builder in the Fitness app: warm-up, cool-down, Work and Recovery steps with time, distance or open goals, and repeat groups. It needs an Apple Watch with watchOS 26. A reader comment says it has no countdown beeper before the next interval. *Lesson:* our export competes with a free Apple feature. Our value is speed: the setup already exists in FIT TMR. Its missing countdown also shows what our users lose when they leave FIT TMR.
- **Apple sample "Customizing workouts with WorkoutKit".** Apple's sample builds, previews and schedules custom workouts, and shows a check mark after the watch completes one. It needs an iPhone with iOS 18 or later and a paired watch with watchOS 11 or later. *Copy:* the preview and schedule flow.

**Lessons for FIT TMR**

- Use the system preview; do not build our own watch runner for this.
- Say clearly that the Workout app runs the plan with its own alerts.
- Keep the export to formats with fixed steps: EMOM, AMRAP and Intervals.
- Our edge over Apple's builder is speed from an existing setup or preset.

### Why we would do it

- Users who already track with the Workout app get heart rate, rings and history without FIT TMR adding HealthKit.
- No entitlement and no Info.plist key is documented. Only a WorkoutKit permission prompt appears, and only for scheduling.
- The conversion is pure and testable. It reuses `WorkoutConfiguration` and the phase order that `TimerEngine` already knows.
- TrainingPeaks and similar services use the same route instead of building a watch runner.

### Why we might not

- watchOS 26 and iOS 26 added a custom workout builder in the Fitness app. People can build intervals there without FIT TMR.
- The Workout app does not have FIT TMR's 3-second preparation, its 3-2-1 beeps, or its ending after the last work interval. The exported plan is similar, not the same.
- WorkoutKit cannot read back heart rate or results for each interval. The scheduled list reports only the date and whether it is complete. Health data stays in HealthKit.
- Scheduling needs a paired Apple Watch. `WorkoutScheduler.isSupported` is false otherwise.
- The preview modifier on the watch needs watchOS 11. On iPhone the sheet runs in a separate process over the app.

### How it fits FIT TMR today

- `WorkoutConfiguration` (`FitnessTimer/Domain/WorkoutConfiguration.swift`) holds the mode, work seconds, rest seconds and rounds. `TimerEngine` (`FitnessTimer/Timing/TimerEngine.swift`) knows the phase order; Intervals ends after the last work phase.
- The iPhone setup screen is `FitnessTimer/Features/WorkoutSetupView.swift`, with a presets button that opens `FitnessTimer/Features/PresetsView.swift`. `WorkoutDraft` (`FitnessTimer/Domain/WorkoutDraft.swift`) validates the setup; `FitnessTimerTests/WorkoutPresentationTests.swift` tests it.
- No WorkoutKit code exists. The FIT TMR 3-second lead-in and 3-2-1 beeps have no WorkoutKit match.

## Technical plan

### Changes to this repository

- `FitnessTimer/Domain/WorkoutExportPlan.swift` (new): pure `nonisolated` `Sendable` type. Input `WorkoutConfiguration`. Output a list of blocks: `(workSeconds, restSeconds?, iterations)`. Return `nil` for REST mode. No WorkoutKit import; the macOS `swift test` run must keep compiling.
- `FitnessTimer/Services/WorkoutKitExporter.swift` (new): `@MainActor` adapter behind `protocol WorkoutExporting` with `makePlan(_:) throws -> WorkoutPlan` and `schedule(_:at:) async -> ScheduleResult`. It converts `WorkoutExportPlan` to `CustomWorkout(activity: .highIntensityIntervalTraining, location: .indoor, displayName:, warmup: nil, blocks:, cooldown: nil)`. Check `CustomWorkout.supportsActivity` and `supportsGoal` first. Keep it out of the watch target.
- `FitnessTimer/Features/WorkoutSetupView.swift`: add the button, `@State private var isPreviewPresented`, and `.workoutPreview(plan, isPresented: $isPreviewPresented)`. Hide the button for REST mode, on iPad and when the draft is invalid.
- `FitnessTimer/App/FitnessTimerApp.swift`: inject the real exporter. `FitnessTimer/Features/TimerPreviews.swift`: inject a fake that never calls WorkoutKit.
- `FitnessTimer/Resources/Localizable.xcstrings`: the strings in Design guidance, with reviewed translations.
- `FitnessTimer.xcodeproj/project.pbxproj`: no new target, entitlement or key is known. Check the WorkoutKit permission prompt text on a device, and check whether iOS 26 needs a usage string.
- `FitnessTimerWatch/`: no change. The watch app does not host the export.

### Steps

1. RED: `FitnessTimerTests/WorkoutExportPlanTests.swift` (new). Assert EMOM 60 s × 10 gives one block with one work step of 60 s, 10 iterations and no recovery. Assert Intervals 40/20 × 8 gives a block of work 40 and recovery 20 with 7 iterations plus a final work-only block, so the plan ends on work like `TimerEngine`. Assert AMRAP 600 s gives one work step of 600 s with 1 iteration. Assert REST returns `nil`.
2. GREEN: implement `WorkoutExportPlan`. REFACTOR: derive seconds from `WorkoutConfiguration` fields only.
3. RED: in `FitnessTimerTests/WorkoutPresentationTests.swift`, assert that export is not possible for REST and is possible for a valid EMOM draft. GREEN: add the flag next to the existing `WorkoutDraft` validation.
4. RED (iOS target only): `FitnessTimerTests/WorkoutKitExporterTests.swift` (new) asserts that `makePlan` makes a `CustomWorkout` whose `blocks.count` and `iterations` match the export plan. GREEN: write the adapter. Mark the test `@MainActor`.
5. Add the button and the preview sheet. RED first: a UI test in `FitnessTimerUITests/SetupLayoutTests.swift` that the button exists for EMOM and is absent for REST, and stays on screen with large text.
6. Optional later commit: scheduling with `requestAuthorization()`, `schedule(_:at:)`, and a list from `scheduledWorkouts` with `remove(_:at:)`.

### Verification

- `swiftformat --lint .`, `swiftlint lint --strict`, `Scripts/verify.sh`; `swift test` on macOS still passes because Domain has no WorkoutKit import.
- iPhone simulator: the preview sheet opens. Scheduling cannot be checked without a paired watch; Apple's sample needs an iPhone on iOS 18 or later and a watch on watchOS 11 or later.
- Device: schedule an Intervals plan, open the Workout app on the watch, confirm that the plan is at the top of the list, run it, and confirm that `scheduledWorkouts` reports completion after a refresh.
- Confirm that REST mode shows no export control. Check German and Russian button text in a narrow window.

## Research

### Platform availability

- `WorkoutKit`, `CustomWorkout`, `IntervalBlock(steps:iterations:)`, `IntervalStep(_:goal:alert:)`, `WorkoutGoal` (`.open`, `.time`, `.distance`, `.energy`), `WorkoutPlan(_:id:)`, `WorkoutScheduler`: iOS 17.0 and later, iPadOS 17.0 and later, watchOS 10.0 and later.
- WorkoutKit also offers `SingleGoalWorkout`, `PacerWorkout` and `SwimBikeRunWorkout`; only `CustomWorkout` fits FIT TMR.
- `View.workoutPreview(_:isPresented:)`: iOS 17.0 and later, watchOS 11.0 and later.
- `WorkoutScheduler`: `shared`, `isSupported`, `requestAuthorization() async -> AuthorizationState` (`authorized`, `denied`, `notDetermined`, `restricted`), `schedule(_:at:)`, `scheduledWorkouts`, `maxAllowedScheduledWorkoutCount`, `markComplete(_:at:)`, `remove(_:at:)`, `removeAllWorkouts()`.
- `WorkoutPlan.openInWorkoutApp()` opens the plan directly in the Workout app. `dataRepresentation(as:)` exports a file.
- People see scheduled plans for the previous and next seven days in the Workout app.

### Entitlements, capabilities and Info.plist keys

- None documented. The framework page says only that scheduling needs the person's permission through `requestAuthorization()`.
- `LM_SKIP_METADATA_EXTRACTION` in `Configuration/Shared.xcconfig` is unaffected; no App Intents are added.

### App Review and policy notes

- WorkoutKit writes no health data, so Guideline 5.1.3 does not apply to this feature by itself.
- Guideline 2.5.1 still applies: use the framework for its intended purpose and describe the integration in the App Store text.
- Do not claim phone-to-watch sync of FIT TMR sessions. The export sends a plan to Apple's Workout app; FIT TMR does not see the result.

### Open questions

- Which `HKWorkoutActivityType` for each mode: `.highIntensityIntervalTraining` for Intervals and `.functionalStrengthTraining` for EMOM are candidates. Check `supportsGoal` for each type.
- Should AMRAP export a timed step or an `.open` step? Timed matches the app.
- Does iOS 26 show a usage string for the scheduler prompt? Unknown; check on a device.
- Should the export live on the watch too? The watch can call `openInWorkoutApp()`, but the watch app's flow does not need it.
- Is the button worth its toolbar space, or should it live only in the preset row menu?

### Sources

- [WorkoutKit framework](https://developer.apple.com/documentation/workoutkit)
- [CustomWorkout](https://developer.apple.com/documentation/workoutkit/customworkout)
- [IntervalBlock](https://developer.apple.com/documentation/workoutkit/intervalblock)
- [IntervalStep](https://developer.apple.com/documentation/workoutkit/intervalstep)
- [WorkoutGoal](https://developer.apple.com/documentation/workoutkit/workoutgoal)
- [WorkoutPlan](https://developer.apple.com/documentation/workoutkit/workoutplan)
- [WorkoutScheduler](https://developer.apple.com/documentation/workoutkit/workoutscheduler)
- [workoutPreview(_:isPresented:)](https://developer.apple.com/documentation/swiftui/view/workoutpreview(_:ispresented:))
- [Apple sample: Customizing workouts with WorkoutKit](https://developer.apple.com/documentation/workoutkit/customizing-workouts-with-workoutkit)
- [WWDC23 10016: Build custom workouts with WorkoutKit](https://developer.apple.com/videos/play/wwdc2023/10016) (notes via [wwdcnotes](https://wwdcnotes.com/documentation/wwdc23-10016-build-custom-workouts-with-workoutkit/))
- [HIG: Workouts](https://developer.apple.com/design/human-interface-guidelines/workouts)
- [DC Rainmaker: Apple Watch workout builder in iOS 26 / watchOS 26](https://www.dcrainmaker.com/2025/09/apple-watch-workout-builder-ios26-watchos26.html)
- [the5krunner: TrainingPeaks and Apple Watch](https://the5krunner.com/2023/12/14/training-peaks-apple-watch-how-to-link-and-execute-your-structured-workouts/)
- [RunKit on the App Store](https://apps.apple.com/us/app/id6468424764)
- [Forum: removing scheduled WorkoutKit workouts](https://origin-devforums.apple.com/forums/tags/wwdc2023-10016)
