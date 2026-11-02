# HealthKit workout session

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Watch: not started. iPhone: a workout session with no workout builder keeps a running workout going and saves nothing (see [Live Activities](live-activities.md)) | Needs product decision for watch recording | Apple Watch (iPhone optional) | Large | — | Changes "no HealthKit session or extended runtime" and "foreground only" |

## Executive summary

An athlete turns on "Record as workout" before an EMOM, AMRAP or Intervals session on the watch. The cues keep coming when the wrist is down, and afterwards the workout is in Apple Health with heart rate and credit for the Activity rings.

Today the watch app runs only while it is on screen. When the athlete lowers the wrist during a burpee set, watchOS can put FIT TMR in the background, and the beeps stop until the wrist comes up. The workout also never reaches Apple Health. Athletes who live by their rings, and CrossFit athletes who expect every interval timer to log the session, have this problem.

This feature needs a product decision. A workout session is the only supported way to keep a watch app running between wrist raises, and it brings Health records. But it changes a stated rule of the app ("no HealthKit session or extended runtime"), adds a Health permission prompt and a privacy policy duty, and puts the app under Apple's health review rules. The effort is more than a week. If we do it, it must be opt-in, off by default, and never used for REST mode.

The largest risk is App Review. Apple's engineers say a workout session used only to keep an app running is not a valid use, and every saved workout counts toward the rings. We must record real exercise only, with accurate data. A smaller risk: Apple Watch runs one workout session at a time, so starting Apple's Workout app ends ours.

## Design guidance

- **Where it appears.** On the watch setup screen for EMOM, AMRAP and Intervals: a "Record as workout" switch above Start. It is off by default and remembered for each mode. It does not appear in REST mode. On iPhone (only if we choose iPhone recording): the same switch on the setup screen, under the mode fields.
- **Permission.** Ask for Health access only when the person first turns the switch on, not at launch. Use the system permission sheet; do not build a copy of it. The usage text is short: "FIT TMR saves your EMOM, AMRAP and Intervals workouts to Health and reads your heart rate during them."
- **States.**
  - Before start: the switch, off or on. If on, Start begins the workout session and the 3-second lead-in at the same time.
  - Denied or restricted: the switch turns off and shows "Health access is off" under it. The workout still runs without recording. Do not add a button that pretends to change Health settings; people change it in the system Settings.
  - Unavailable (the device reports that Health data is not available): hide the switch.
  - Running: the screen does not change. watchOS keeps FIT TMR on screen at wrist raise. Do not add heart rate to the main clock in the first version; the clock and the phase stay the largest items.
  - Paused: the workout session pauses with the timer.
  - Finished: the completed screen adds one line: "Saved to Health". If the person resets before the first work phase ends, discard the recording and show "Too short to save".
  - Another app starts a workout: our session ends. The timer continues in the foreground; show "Recording stopped" on the completed screen instead of "Saved to Health".
- **Copy.** Verb first and short. All new strings are drafts and need a reviewed translation in the String Catalog. Use Apple's localized name of the Health app (Salud, Santé, ヘルスケア and so on):

| English | de | es | fr | it | ja | ko | pt-BR | ru | zh-Hans | zh-Hant |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Record as workout | Als Workout aufzeichnen | Registrar como entrenamiento | Enregistrer comme séance | Registra come allenamento | ワークアウトとして記録 | 운동으로 기록 | Registrar como treino | Записать как тренировку | 记录为训练 | 記錄為訓練 |
| Saved to Health | In Health gesichert | Guardado en Salud | Enregistré dans Santé | Salvato in Salute | ヘルスケアに保存済み | 건강에 저장됨 | Salvo no Saúde | Сохранено в «Здоровье» | 已存储到“健康” | 已儲存到「健康」 |
| Health access is off | Health-Zugriff ist aus | El acceso a Salud está desactivado | L’accès à Santé est désactivé | L’accesso a Salute è disattivato | ヘルスケアへのアクセスがオフです | 건강 접근이 꺼져 있음 | O acesso ao Saúde está desativado | Доступ к «Здоровью» выключен | “健康”访问已关闭 | 「健康」取用已關閉 |
| Too short to save | Zu kurz zum Sichern | Demasiado corto para guardar | Trop court pour être enregistré | Troppo breve per salvarlo | 短すぎるため保存されません | 너무 짧아 저장하지 않음 | Curto demais para salvar | Слишком коротко для сохранения | 时间太短，未存储 | 時間太短，未儲存 |
| Recording stopped | Aufzeichnung beendet | Registro detenido | Enregistrement arrêté | Registrazione interrotta | 記録が停止しました | 기록 중단됨 | Registro interrompido | Запись остановлена | 记录已停止 | 記錄已停止 |

- **Visual language.** The switch uses the orange `#FF6B1A` tint on the near-black `#0B0B0C` setup screen with chalk `#F4F2EE` text. "Saved to Health" is chalk text in Barlow on the completed screen; do not add a heart or ring graphic. Never draw Activity rings or use ring colours; Apple allows rings only for Move, Exercise and Stand, in their original look.
- **Accessibility.** The switch has a VoiceOver label ("Record as workout") and a hint ("Saves this workout to Health"). Its row grows with Dynamic Type and keeps Start reachable on a 42 mm watch. The state lines are text, not only an icon or colour.
- **iPhone, iPad and Apple Watch.** Watch first: it has the heart-rate sensor and the wrist-down problem. iPhone recording (iOS 26 and later) gets heart rate only from a paired Bluetooth sensor; decide it separately. iPad: out of scope for the first version; no switch.
- **What not to do.** Do not record REST mode. Do not turn the switch on by default. Do not ask for Health access at launch. Do not request data types we do not use. Do not show heart rate or calories that we did not measure. Do not say that the phone and the watch share the workout.
- **Human Interface Guidelines:** [Workouts](https://developer.apple.com/design/human-interface-guidelines/workouts) and [HealthKit](https://developer.apple.com/design/human-interface-guidelines/healthkit).

## Background

### What this feature enables

- A CrossFit athlete runs a 20-minute AMRAP on the watch. Between rounds the wrist is down on the rower handle. With a workout session, the 3-2-1 beeps and the end tone still play. Afterwards the Fitness app shows a 20-minute functional strength workout with heart rate.
- An athlete does Intervals 40/20 × 8 on an assault bike and checks the watch only now and then. The watch keeps FIT TMR on screen at each wrist raise, with the correct phase.
- A person who closes the Exercise ring every day uses FIT TMR for conditioning. Today they must also start Apple's Workout app, which ends any other app's workout session. With this feature, one app does both.

**How the Apple technology works.** *HealthKit* is the health database on the device, behind the Health app. The app asks the person for permission for each data type; the prompt shows the app's own explanation. A *workout session* tells the system that a workout runs. On Apple Watch this keeps the app running between wrist raises, turns on heart-rate sensing and shows the app when the wrist comes up. A *live workout builder* collects samples such as heart rate and active energy, and saves one workout record at the end; this gives credit to the Activity rings. *Activities* split one workout into parts, such as work and rest. Only one workout session runs on the watch at a time. Since iOS 26, iPhone can run a workout session too, with heart rate only from a paired Bluetooth sensor. App Review requires HealthKit use for real health and fitness purposes, with accurate data.

### How other apps do it

- **Seconds (interval timer, Runloop).** The developer's Apple Watch help guide (from the earlier research; on 2026-10-31 the page was behind a bot check and search excerpts were read instead) says the watch app runs on its own, saves workouts to Health and keeps running in the background. The person must choose an activity from the list for Seconds to keep running when the wrist is lowered. The guide warns that Apple Watch allows one workout session at a time, so starting a workout in another app ends Seconds' session. *What works:* a clear activity choice and an honest warning. *Copy:* name the activity type, and tell people that another workout app stops ours.
- **Intervals Pro (interval timer).** Its App Store page claims workouts "contribute to the Apple Watch Activity Rings", "Run in the background with the screen locked", "Workout History using Apple Health data", Bluetooth heart-rate sensors on iPhone and iOS 26 Health tracking on iPhone. Its release notes say Health permission is not required when Fitness Tracking is off (version 2026.3.3) and give "more control when Apple Health is unwanted or not yet set up" (version 2026.4). *What works:* recording is optional, and the app works without Health. *Copy:* an opt-in switch and a full timer without permission. *Avoid:* history built on Health data; FIT TMR has no history.
- **Atlon WOD Timer (CrossFit timer).** Its App Store page says it "saves your workouts to Apple Health, so your Activity rings stay up to date", that "if the app ever quits mid-workout, your workout still makes it to Apple Health", and (version 4.2) that strength sessions save as strength training. The app requires an Apple Watch and shows heart rate on the main workout screen. *What works:* the right activity type for the format, and recovery after a crash. *Copy:* map each mode to a fitting type; finish or recover the workout after a crash.
- **SmartWOD Timer (CrossFit timer).** Its App Store page says workouts can be saved to Apple Health and that the app "Runs in the background". The App Privacy section of the same page lists no health data category. *Lesson:* the App Store privacy label must match the Health use. If we record workouts, we must update the label and the privacy manifest.
- **Apple sample "Build a workout app for Apple Watch".** Apple's sample (WWDC21 session 10009) builds a watch workout app with HealthKit and SwiftUI: a session, a live builder, metrics and a summary. *Copy:* the session and builder life cycle.

**Lessons for FIT TMR**

- Make recording an opt-in switch; the timer must work fully without Health.
- Choose an honest activity type for each mode; never record REST mode.
- Warn that another workout app ends our session.
- Recover or finish the workout after a crash, and keep the privacy label correct.

### Why we would do it

- People who use interval timers expect the session in Health and in the rings.
- A workout session is the only supported way to keep a watch app running between wrist raises for a long interval set. An extended runtime session does not fit (see [watch extended runtime](watch-extended-runtime.md)): self-care is 10 minutes frontmost, mindfulness is 1 hour frontmost, physical therapy is 1 hour in the background, and none turns on heart-rate collection.
- Apple's guidance says watchOS shows the app between wrist raises during an active workout session. That matches a gym timer.
- Cues would play with the wrist down, which removes the largest limit of the watch app.

### Why we might not

- It changes README and AGENTS.md rules. It needs a documented product decision.
- App Review Guideline 2.5.1 requires HealthKit "for health and fitness purposes". Guideline 5.1.3 forbids false or inaccurate data in HealthKit. Apple DTS told a developer (forum thread 780220) that a long session which only wants background runtime is not a valid use, and that saved workouts always affect the rings.
- REST mode is open-ended counting between lifting sets. Recording it as exercise would write wrong exercise minutes. It must not record.
- Apple Watch runs one workout session at a time. Starting a workout in another app ends ours.
- Mirroring to iPhone would link the phone and watch sessions. Today the watch session is independent, there is no App Group, and the docs must not imply sync. Mirroring is out of scope (see [live session sync](live-session-sync.md)).
- Battery use goes up. Unit tests cannot use HealthKit, so the real path needs device checks.
- A Health permission, usage strings, a privacy label change and a privacy policy update are new duties.

### How it fits FIT TMR today

- The watch app (`FitnessTimerWatch/`) owns an independent `TimerSession` and asks for no HealthKit session or extended runtime. AGENTS.md and README.md state this.
- `FitnessTimerWatch/FitnessTimerWatchApp.swift` calls `session.setForeground(phase == .active)` on scene changes. Time comes from an injected clock, so elapsed time is correct after the wrist comes up, but cues stop while the app is in the background.
- `FitnessTimer/Timing/TimerDependencies.swift` holds the injected interfaces (`TimerClock`, `CuePlaying`, `HapticPlaying`, `ScreenAwakeControlling`). A recorder would follow the same pattern.
- The watch setup screen is `WatchWorkoutView.setup` in `FitnessTimerWatch/WatchTimerRootView.swift`. The iPhone setup screen is `FitnessTimer/Features/WorkoutSetupView.swift`.
- There are no entitlements files and no Health usage strings in `Configuration/FitnessTimerWatch-Info.plist` or `Configuration/FitnessTimer-Info.plist`. `FitnessTimer/Resources/PrivacyInfo.xcprivacy` declares only UserDefaults use.

## Technical plan

### Changes to this repository

- `FitnessTimer.xcodeproj/project.pbxproj`: add checked-in entitlements to `FitnessTimerWatch` (and `FitnessTimer` if iPhone recording is chosen) with `com.apple.developer.healthkit: true`. Create `Configuration/FitnessTimerWatch.entitlements` (new) and set the watch target's `CODE_SIGN_ENTITLEMENTS`. Add `NSHealthShareUsageDescription` and `NSHealthUpdateUsageDescription` to the checked-in Info.plists. Add `WKBackgroundModes: [workout-processing]` to the watch target; the exact value is not verified, so confirm it in Xcode's Capabilities pane before committing. Background delivery (`com.apple.developer.healthkit.background-delivery`) is not needed; the app does not observe Health changes.
- `FitnessTimer/Timing/TimerDependencies.swift`: add `@MainActor protocol WorkoutRecording` with `begin(_ configuration: WorkoutConfiguration) async throws`, `markPhase(_ phase: TimerPhase, at: Date)`, `pause()`, `resume()`, `finish() async throws` and `discard()`. Add `struct NoWorkoutRecorder: WorkoutRecording` as the default.
- `FitnessTimer/Domain/WorkoutRecordingPlan.swift` (new): pure `nonisolated` `Sendable` value. It says whether a mode may record and maps `WorkoutMode` to an activity enum of our own (HIIT, functional strength, cross training). Keep HealthKit imports out of Domain, so `swift test` on macOS still compiles.
- `FitnessTimer/Timing/TimerSession.swift`: accept `recorder: any WorkoutRecording` in `init`. Add `start(_:recordAsWorkout:)`. Call the recorder on start, pause, resume, phase change and completion. Never call it in REST mode.
- `FitnessTimerWatch/HealthKitWorkoutRecorder.swift` (new) and, if iPhone recording is chosen, `FitnessTimer/Services/HealthKitWorkoutRecorder.swift` (new): `@MainActor final class` that owns `HKHealthStore`, `HKWorkoutSession` and `HKLiveWorkoutBuilder`. Delegate callbacks are `nonisolated`; hop to the main actor with `Task { @MainActor in ... }`. Do not use `@unchecked Sendable`.
- `FitnessTimerWatch/FitnessTimerWatchApp.swift` and `FitnessTimer/App/FitnessTimerApp.swift`: inject the real recorder. `FitnessTimer/Features/TimerPreviews.swift` and `FitnessTimerWatch/WatchPreviews.swift`: inject `NoWorkoutRecorder`.
- `FitnessTimerWatch/WatchTimerRootView.swift` (`WatchWorkoutView.setup` and `completion`) and `FitnessTimer/Features/WorkoutSetupView.swift`: add the "Record as workout" switch and the finish lines. Hide the switch in REST mode. (The earlier plan named `WatchControlsView.swift`; that file is the running controls list, not setup.)
- `FitnessTimer/Persistence/WorkoutStore.swift`: store the switch for each mode.
- `FitnessTimer/Resources/PrivacyInfo.xcprivacy` and the App Store privacy label: declare the Health data.
- `FitnessTimer/Resources/Localizable.xcstrings`: the strings in Design guidance and the usage descriptions, with reviewed translations.
- `README.md`, `AGENTS.md`: update the foreground-only and no-HealthKit statements.

### Steps

1. RED: `FitnessTimerTests/WorkoutRecordingPlanTests.swift` (new). Assert that REST cannot record, that EMOM maps to functional strength and that Intervals maps to HIIT. GREEN: add the Domain type. REFACTOR: none.
2. RED: in `FitnessTimerTests/TimerSessionTests.swift`, add a `FakeWorkoutRecorder` that logs calls. Assert that `start(config, recordAsWorkout: true)` calls `begin` once, a work-to-rest boundary calls `markPhase`, `pause()` and `resume()` forward, and completion calls `finish`. Assert that a reset before the first work phase ends calls `discard`. Assert that REST mode never calls the recorder. Use the fake clock from `FitnessTimerTests/SessionFixture.swift`; do not wait for time.
3. GREEN: extend `TimerSession`. Keep the time derivation unchanged.
4. RED: a store test that the switch is remembered for each mode (`FitnessTimerTests/WorkoutStoreTests.swift`), and a watch UI test in `FitnessTimerWatchUITests/WatchWorkoutTests.swift` that the switch is absent in REST. GREEN: add the switch.
5. Implement `HealthKitWorkoutRecorder`: request authorization for heart rate and active energy when the switch is first turned on; `prepare()`, `startActivity(with:)`, `beginCollection`, `beginNewActivity(configuration:date:metadata:)` and `endCurrentActivity(on:)` for each phase, `stopActivity(with:)`, `endCollection`, `finishWorkout`, then `end()`. Discard the workout if the person resets before the first work phase ends (HIG: discard very brief sessions). Handle the session ending from outside ("Recording stopped").
6. Update `FitnessTimer.xcodeproj/project.pbxproj`, the entitlements and the usage strings. Commit each step green with zero warnings.

### Verification

- `swiftformat --lint .`, `swiftlint lint --strict`, `Scripts/verify.sh` with both runtimes. Unit tests use fakes only.
- Watch simulator: the Health prompt appears when the switch is first turned on; denial shows "Health access is off" and the workout still runs. Wrist-down cannot be simulated.
- Physical watch: start a 10-round EMOM with recording on, lower the wrist, check that cues still play, raise the wrist, check that the app shows the correct time, and check the workout in Health and the rings. Start Apple's Workout app during a run and check "Recording stopped".
- iPhone device (only if chosen): lock the phone during a session and check the lock-access prompt and the saved workout. Simulators cannot test heart-rate sensors.
- Confirm that REST mode writes nothing to Health.

## Research

### Platform availability

- `HKWorkoutSession`: watchOS 2.0 and later; iOS 17.0 and later as a mirrored session; primary sessions on iPhone and iPad came with the WWDC25 update (`HKLiveWorkoutBuilder` is iOS 26.0 and later).
- States (`HKWorkoutSessionState`): `notStarted`, `prepared`, `running`, `paused`, `stopped`, `ended`.
- `HKWorkoutActivity` and `beginNewActivity` / `endCurrentActivity`: iOS 16 and later, watchOS 9 and later.
- `startMirroringToCompanionDevice`: watchOS 10 and later. HealthKit launches the iPhone app in the background; it has about 10 seconds to call the start handler.
- iPhone differences (WWDC25 322): no heart-rate sensor; heart rate from a Bluetooth GATT sensor; a one-time prompt grants access while locked; Live Activities and Siri intents are optional; the system restores the session after a crash.
- `WKExtendedRuntimeSession` limits: self-care 10 minutes frontmost, mindfulness 1 hour frontmost, physical therapy 1 hour in the background.

### Entitlements, capabilities and Info.plist keys

- `com.apple.developer.healthkit` (HealthKit capability) on each target that uses HealthKit.
- `NSHealthShareUsageDescription` and `NSHealthUpdateUsageDescription`; the App Store requires both when the app reads and writes.
- watchOS Background Modes: workout processing. The exact plist value is not verified; check it in Xcode.
- Not needed: background delivery, App Groups.

### App Review and policy notes

- 2.5.1: HealthKit must serve health and fitness purposes and integrate with the Health app.
- 5.1.3: no false or inaccurate data; disclose the data collected; no health data in iCloud.
- 5.2.5: do not draw Activity rings in a way that resembles the Activity control.
- HIG HealthKit: request access only when needed; explain the use in the permission text; do not build screens that copy the permission sheet; use Activity rings only for Move, Exercise and Stand, without changes to their look.
- HIG Workouts: if a session ends a few seconds after it starts, discard the data or ask; use large, high-contrast text during movement.
- Forums: DTS says a workout session used only for runtime is not valid, and any saved workout affects the rings (thread 780220). A watch extension was rejected over ring behaviour (thread 93703).

### Open questions

- Do we accept the change to the "no HealthKit session or extended runtime" rule? This is the product decision.
- Which activity types to use, and do rest parts use the same type or `.preparationAndRecovery`?
- Should iPhone recording ship, or the watch only?
- Does "Record as workout" stay off by default? Off matches the opt-in policy.
- Do we show heart rate on the running screen in a later version?
- How do we word the README so that phone and watch stay independent?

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
- [HIG: HealthKit](https://developer.apple.com/design/human-interface-guidelines/healthkit)
- [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Forum: HKWorkoutSession without affecting activity rings](https://developer.apple.com/forums/thread/780220)
- [Forum: Extended runtime vs HKWorkoutSession](https://origin-devforums.apple.com/forums/thread/773305)
- [Apple sample: Build a workout app for Apple Watch](https://developer.apple.com/documentation/healthkit/build-a-workout-app-for-apple-watch)
- [Seconds: Apple Watch guide](https://www.intervaltimer.com/help/guides/apple-watch) (earlier research; bot check on 2026-10-31)
- [Intervals Pro on the App Store](https://apps.apple.com/us/app/interval-timer-intervals-pro/id957586938)
- [CrossFit & WOD Timer by Atlon on the App Store](https://apps.apple.com/us/app/wodscribe/id1522683306)
- [SmartWOD Timer on the App Store](https://apps.apple.com/us/app/smartwod-timer-wod-clock/id1248966041)
