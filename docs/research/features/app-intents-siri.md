# App Intents, Siri, Shortcuts and Spotlight

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Do | iPhone, iPad, Apple Watch | Medium | [Stored settings](stored-settings.md) (done) | None |

## Executive summary

An athlete can say "Start EMOM in FIT TMR" or "Pause in FIT TMR" and the timer obeys. The same actions appear in Spotlight and in the Shortcuts app with no setup, so a person can also tap them or chain them with other apps.

In a gym, hands are busy, chalky or wet. Today a person must unlock the phone, open FIT TMR, pick a mode and tap START. A lifter between sets and an athlete who sets up a class timer both lose time to this. FIT TMR tells the system nothing about what it can do, so Siri and Shortcuts cannot help.

We recommend this work. It is about one week. It keeps the "foreground only" rule: an action that starts or resumes a workout opens FIT TMR on screen. It is also the base for [controls](controls.md), the [Action button](action-button.md), [watch controls](watch-controls.md), [widgets](widgets.md) and [Live Activities](live-activities.md). Each of those runs these same actions. The open decision: what "Start rest" means when no workout runs (see Design guidance).

The largest risk is voice recognition of the name "FIT TMR". It is not a common word, and Siri may not hear it correctly. We must test it on a device in all 11 languages. A second limit: FIT TMR keeps the running workout only in memory. If the system closes the app, "Pause" has nothing to pause and must say so clearly.

## Design guidance

- **Where it appears.** Siri (voice, or type to Siri), Spotlight (type "FIT TMR"), the Shortcuts app (an "FIT TMR" section with all actions) and, later, controls, the Action button and widgets. The person starts nothing in FIT TMR to set it up. App Shortcuts are available as soon as the app is installed.
- **The actions, in priority order.** Apple allows up to 10 App Shortcuts and recommends two to five. Offer four App Shortcuts: "Start EMOM / AMRAP / Rest / Intervals" (one shortcut with a mode choice), "Start last workout", "Pause" and "Resume". Expose "Reset", "Add round" and "Start rest" as Shortcuts app actions only.
- **Spoken phrases.** Short and verb first. Each phrase must contain the app name. English examples: "Start EMOM in FIT TMR", "Start my last workout in FIT TMR", "Pause FIT TMR", "Resume FIT TMR". Each language gets its own natural phrases, written by the translator, not word-for-word copies.
- **Before start.** "Start" actions open FIT TMR on the running screen with the normal three-second lead-in, the **3, 2, 1** beeps and the start tone. No confirmation step: the person asked for it.
- **Running.** "Pause" stops the timer and the app stays where it is. Siri answers in one short line, for example "Paused." Do not repeat the app name; the system shows it.
- **Paused.** "Resume" opens FIT TMR and continues at once, as the in-app Resume does.
- **Finished or nothing running.** "Pause", "Resume", "Add round" and "Start rest" answer "No workout is running." and change nothing. "Start" while a workout runs answers "A workout is already running." and does not restart it.
- **Unavailable.** If the app was closed by the system, a running workout is gone. Answer "No workout is running." Never guess.
- **Open decision: "Start rest".** In Rest mode, work counts up until the person taps Start Rest, then the recovery counts down. Between sets, "Start rest" from Siri most likely means "count down my recovery now". The product owner must choose: (a) start Rest mode at the work phase, as the START button does, or (b) start the recovery countdown at once. We recommend (b). It needs a small timer change.
- **Copy (all through the String Catalog, reviewed in all 11 languages).** Reuse existing catalog entries where they exist:

  | Key | en | es | de | fr | it | pt-BR | ru | ja | ko | zh-Hans | zh-Hant |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | Pause (exists) | Pause | Pausar | Pause | Pause | Pausa | Pausar | Пауза | 一時停止 | 일시 정지 | 暂停 | 暫停 |
  | Resume (exists) | Resume | Reanudar | Weiter | Reprendre | Riprendi | Retomar | Продолжить | 再開 | 재개 | 继续 | 繼續 |
  | Start Rest (exists) | Start Rest | Descansar | Erholung starten | Passer au repos | Avvia recupero | Descansar | Начать отдых | 休憩開始 | 휴식 시작 | 开始休息 | 開始休息 |
  | Add round (exists) | Add round | Sumar ronda | Runde zählen | Ajouter un tour | Aggiungi round | Adicionar rodada | Добавить раунд | ラウンドを追加 | 라운드 추가 | 增加一轮 | 增加一回合 |
  | Start last workout (new, draft) | Start last workout | Iniciar último entrenamiento | Letztes Workout starten | Lancer la dernière séance | Avvia ultimo allenamento | Iniciar último treino | Начать последнюю тренировку | 前回のワークアウトを開始 | 마지막 운동 시작 | 开始上次训练 | 開始上次訓練 |
  | No workout is running. (new, draft) | No workout is running. | No hay ningún entrenamiento en curso. | Es läuft kein Workout. | Aucune séance en cours. | Nessun allenamento in corso. | Nenhum treino em andamento. | Тренировка не запущена. | 実行中のワークアウトはありません。 | 진행 중인 운동이 없습니다. | 没有正在进行的训练。 | 沒有進行中的訓練。 |

  New entries are drafts. A native reviewer must approve them before release. Mode names EMOM and AMRAP are not translated. Spoken phrases live in a separate App Shortcuts String Catalog (see Technical plan).
- **FIT TMR visual language.** The system draws Siri and Spotlight. FIT TMR controls only the action title, an SF Symbol per action and the tint. Use the mode symbols the setup screen already uses: `arrow.trianglehead.2.clockwise.rotate.90` (EMOM), `flame` (AMRAP), `pause.circle` (Rest), `repeat` (Intervals). Set the App Shortcut tint to orange `#FF6B1A`. When the app opens, it shows the normal running screen: near-black `#0B0B0C`, chalk `#F4F2EE`, orange work, blue `#4DA3FF` rest, Barlow Condensed digits and large controls.
- **Discoverability.** Show one small Siri tip on the setup screen, for example under START, that the person can dismiss for good. Do not add a tutorial screen.
- **Accessibility.** Siri answers must make sense with no screen (AirPods, HomePod). Every action title is a VoiceOver label. Answers state the result, not the colour or the icon.
- **iPhone, iPad and Apple Watch.** iPhone and iPad offer the same actions. The watch offers its own copy of the actions. They control only the watch's own timer. A phrase said to the watch never controls the phone, and the reverse. Do not say or imply that the two devices share a workout.
- **What not to do.** No action that only opens the app (the system already does that). No marketing in answers. No humour in answers; people hear them many times. Do not start a workout silently in the background. Do not use the words "Hey Siri" in the app; the system reserves them.
- **Human Interface Guidelines:** [Siri](https://developer.apple.com/design/human-interface-guidelines/siri) and [App Shortcuts](https://developer.apple.com/design/human-interface-guidelines/app-shortcuts).

## Background

### What this feature enables

- **Between sets.** A lifter racks the bar, the phone is on the bench. She says "Start rest in FIT TMR". The phone opens FIT TMR and the recovery count starts.
- **Class set-up.** A coach props an iPad against the wall and says "Start EMOM in FIT TMR". The class sees the lead-in and the 3, 2, 1 without the coach walking to the iPad.
- **Automation.** An athlete builds a Shortcuts automation: "When I connect to the gym Wi-Fi, open FIT TMR and start my last workout." Or a Focus that starts music and then the timer.
- **Spotlight.** A person types "FIT" in Spotlight and taps "Start last workout" from the results.

**The Apple technology in plain words.** *App Intents* is Apple's way for an app to describe the things it can do. Each action is an *intent*: a name, a few inputs (such as the workout mode) and the work to do. Xcode reads these descriptions when it builds the app, so the system knows them before the app ever runs. An *App Shortcut* is an intent with ready-made spoken phrases, a title and an icon. App Shortcuts work at once after install, in Siri, Spotlight and the Shortcuts app. The person does not set anything up. An action can run without showing the app, or it can bring the app to the screen. FIT TMR must bring the app to the screen for any action that starts or resumes the timer, because cues and the keep-awake behaviour work only in the foreground. The same intents later drive controls, widget buttons and Live Activity buttons.

### How other apps do it

- **Apple Clock (Timer).** People say "Set a timer for 90 seconds". The Shortcuts "Start Timer" action takes a fixed duration or asks each time, and people can put it on the Action button ([BGR](https://bgr.com/2208560/iphone-screen-set-timer-without-opening-app-how/)). Apple's own guidance describes the Action button "Set Timer" action: it does not open Clock; it asks for a duration and then starts a Live Activity ([HIG: Action button](https://developer.apple.com/design/human-interface-guidelines/action-button)).
  - Works: one short phrase, one input, an immediate visible result.
  - Copy: a mode input with familiar values. Avoid: we cannot copy "do not open the app", because FIT TMR is foreground only.
- **MultiTimer.** Each timer gets four phrases: "Start / Pause / Resume / Stop [timer label] using MultiTimer". The person assigns them in the timer's settings. The help page says Siri cannot reach single intervals: "it is very difficult for Siri to access timer intervals - it just does not understand them" ([MultiTimer help](https://help.multitimer.net/how-tos-for-ios/how-to-set-a-timer-with-siri)).
  - Works: the same four verbs as a physical stopwatch.
  - Copy: Start, Pause, Resume. Avoid: per-item setup in settings (App Shortcuts need none) and voice control of single intervals inside a workout.
- **Streaks.** Each habit has an "Add to Siri" button where the person records a custom phrase. The phrases can be combined in one custom shortcut to log several habits at once ([MacStories review, Streaks 4](https://www.macstories.net/reviews/streaks-4-adds-ipad-support-timed-tasks-healthkit-improvements-and-siri-shortcuts/)). This review describes the older SiriKit-era model; the current app may differ.
  - Works: actions that combine well in the Shortcuts app.
  - Avoid: the manual "Add to Siri" step. App Shortcuts remove it.
- **Just Timers.** Shortcuts can build interval sets and control timers by voice. The App Store page states a limit: "Shortcuts and URLs can only run when the app is open or notification is tapped", and later "Run Actions can only run automatically when the app is open" ([App Store](https://apps.apple.com/us/app/just-timers/id1453573845)).
  - Works: honest notes about what runs in the background.
  - Copy: say clearly that FIT TMR opens to run the timer.
- **Apple sample "Trails".** It registers App Shortcuts at app launch, shows a Siri tip in the related screen, sets App Shortcut colours in Info.plist and gives both a spoken and a visual answer. It recommends "usually between two and five intents, and not more than ten" as App Shortcuts ([Accelerating app interactions with App Intents](https://developer.apple.com/documentation/appintents/acceleratingappinteractionswithappintents)).

**Lessons for FIT TMR**

- Use few App Shortcuts (four) and make the rest Shortcuts actions.
- Use the physical-stopwatch verbs: Start, Pause, Resume.
- Control the whole workout. Do not try to address single intervals or rounds by voice.
- Give a short answer that works with no screen, and a clear "No workout is running." when there is nothing to act on.
- Say plainly that FIT TMR opens to run the timer.

### Why we would do it

- Voice start of a rest or a workout is the most useful hands-free action in a gym.
- The actions appear in Spotlight and the Shortcuts app with no setup.
- Controls, the Action button, widgets and Live Activities all run App Intents. Building them once avoids duplicate code.
- Input checks reuse the existing workout validation. No second set of rules.
- Apple's new App Intents testing tools (iOS 27) run the real actions in tests, which fits the test-first rule.

### Why we might not

- "FIT TMR" is not a natural spoken word. Siri recognition is not verified in any language.
- The running workout lives only in app memory. If the system ends the app, Pause, Resume, Add round and Start rest have nothing to act on.
- Background cues are not allowed, so no action can run a workout silently. Every start opens the app.
- The App Intents testing tools need iOS 27. The app supports iOS 26, so those tests run only on iOS 27 simulators.
- One developer with separate phone and watch shortcut lists reported that the watch heard the phrase but never ran the action. Apple asked for a Feedback report. Watch Siri reliability is unknown.

### How it fits FIT TMR today

- No App Intents exist. `Configuration/Shared.xcconfig` sets `LM_SKIP_METADATA_EXTRACTION = YES`, which turns off the step that reads intent descriptions at build time.
- `WorkoutMode` in `FitnessTimer/Domain/WorkoutConfiguration.swift` is a `String`-backed, `CaseIterable`, `Sendable` enum with a localized `title` and a `symbol` per mode. `WorkoutConfiguration.init(mode:workSeconds:restSeconds:rounds:)` throws `ConfigurationError.outOfRange` when a value the mode uses is outside its field limits.
- `TimerSession` (`FitnessTimer/Timing/TimerSession.swift`) has `start`, `pause`, `resume`, `reset`, `addRound`, `removeRound` and `startRest`. `startRest()` acts only in Rest mode during the work phase.
- `WorkoutLibrary` (`FitnessTimer/Persistence/WorkoutLibrary.swift`) keeps the selected mode and each mode's last setup in the injected `WorkoutStore`. "Start last workout" can read them.
- Both apps create the session and the library in `init()`: `FitnessTimer/App/FitnessTimerApp.swift` and `FitnessTimerWatch/FitnessTimerWatchApp.swift`.
- The watch target compiles every file under `FitnessTimer/` except the ones listed as membership exceptions in `FitnessTimer.xcodeproj/project.pbxproj`. A new `FitnessTimer/Intents/` folder therefore builds into both apps unless excluded.
- Domain text already uses `LocalizedStringResource`, the type App Intents use for titles.

## Technical plan

### Changes to this repository

- `Configuration/Shared.xcconfig`: remove `LM_SKIP_METADATA_EXTRACTION = YES`. The App Intents metadata step must run. No public Apple page describes this setting; only the project comment does.
- `FitnessTimer/Intents/WorkoutMode+AppEnum.swift` (new): `extension WorkoutMode: AppEnum` with `typeDisplayRepresentation` and `caseDisplayRepresentations` built from `title` and `symbol`. Keep `FitnessTimer/Domain/WorkoutConfiguration.swift` free of `import AppIntents` so `swift test` on macOS stays pure.
- `FitnessTimer/Intents/StartTimerIntent.swift` (new): `@Parameter var mode: WorkoutMode`, optional `workSeconds`, `restSeconds`, `rounds` that default to the stored setup for that mode. `static let supportedModes: IntentModes = .foreground(.immediate)`. `@MainActor func perform()`. Do not name it `StartWorkoutIntent`: App Intents already has a `StartWorkoutIntent` protocol for HealthKit workout apps, and FIT TMR has no workout session.
- `FitnessTimer/Intents/StartLastWorkoutIntent.swift` (new): starts `WorkoutLibrary.selectedMode` with its stored configuration. With no selected mode it returns the dialog "No workout is running." or a clearer "Choose a workout in FIT TMR first." (copy decision).
- `FitnessTimer/Intents/TimerControlIntents.swift` (new): `PauseTimerIntent`, `ResumeTimerIntent`, `ResetTimerIntent`, `AddRoundIntent`, `StartRestIntent`. Avoid the names `PauseWorkoutIntent` and `ResumeWorkoutIntent`; App Intents has protocols with those names. Use `supportedModes = [.background, .foreground(.dynamic)]` for Pause, Reset and Add round. Use `.foreground(.immediate)` for Resume and Start rest, because cues and keep-awake need the foreground. Do not use `openAppWhenRun`; it is deprecated in iOS 26.
- `FitnessTimer/Intents/FitnessTimerShortcuts.swift` (new): `AppShortcutsProvider` with four App Shortcuts in priority order. Phrases such as `"Start \(\.$mode) in \(.applicationName)"`. Localize phrases in an `AppShortcuts.xcstrings` catalog (Xcode's catalog for App Shortcut phrases; confirm the name on Xcode 27.2). Extend `Scripts/tests/test_string_catalog.py` to check that catalog for all 11 languages.
- `FitnessTimer/App/FitnessTimerApp.swift`: in `init()`, register the session and the library with `AppDependencyManager.shared.add(dependency:)` and call `FitnessTimerShortcuts.updateAppShortcutParameters()`.
- `FitnessTimerWatch/FitnessTimerWatchApp.swift`: the same registration. Decide whether the watch uses the shared provider from `FitnessTimer/Intents/` or its own `FitnessTimerWatch/WatchShortcuts.swift` (new); see Open questions. Add iOS-only intent files, if any, to the watch membership exceptions in `FitnessTimer.xcodeproj/project.pbxproj`.
- Optional, in `Configuration/FitnessTimer-Info.plist`: `NSAppIconActionTintColorName`, `NSAppIconComplementingColorNames`, `INAlternativeAppNames` (for example "fit timer" as an alternative spoken name).
- Intent tests through the real system: add them to the existing `FitnessTimerUITests` target (a UI testing bundle, same team `ZHKQWG3G6W`). Add a new target only if the framework requires its own bundle.
- No entitlement is required for App Intents or App Shortcuts.

### Steps

1. RED: add `FitnessTimerTests/WorkoutModeAppEnumTests.swift` (new). Assert that `WorkoutMode.caseDisplayRepresentations` has one entry for every `WorkoutMode.allCases` value and that each title equals `mode.title`. Run it and confirm it does not compile. GREEN: add the `AppEnum` extension.
2. RED: add `FitnessTimerTests/StartTimerIntentTests.swift` (new). Build a `TimerSession` with the doubles in `FitnessTimerTests/SessionFixture.swift` (`ManualTimerClock`, `RecordingCuePlayer`, `RecordingHapticPlayer`, `RecordingScreenController`) and an `InMemoryWorkoutStore`. Register it with `AppDependencyManager`. Set `mode = .emom`, `workSeconds = 60`, `rounds = 10`, call `try await intent.perform()` and assert `session.status == .running` and `session.configuration.mode == .emom`. Second test: `workSeconds = 0` throws `ConfigurationError.outOfRange`. Third test: a running session is not restarted. GREEN: `perform()` calls `session.start(try WorkoutConfiguration(mode:workSeconds:restSeconds:rounds:))`. If `@Dependency` cannot resolve in a unit test, record this in the task `context.md` and cover `perform()` with the system tests in step 6.
3. RED: tests for the control intents. `PauseTimerIntent` on a ready session returns the "No workout is running." dialog and leaves `status == .ready`; on a running session it sets `.paused`. Repeat for Resume, Reset, Add round (assert `countedRounds`) and Start rest. GREEN: thin `perform()` bodies that call the existing `TimerSession` methods.
4. RED/GREEN for `StartLastWorkoutIntent` with an `InMemoryWorkoutStore`: a stored selected mode starts that mode's stored configuration; no selected mode returns the dialog.
5. Add the `AppShortcutsProvider`, the `init()` registration and the phrase catalog. Remove `LM_SKIP_METADATA_EXTRACTION`. Run the fast checks. The build log must show `appintentsmetadataprocessor`, and the app bundle must contain `Metadata.appintents`.
6. RED: a system-level test in `FitnessTimerUITests` with `AppIntentsTesting`: run `StartTimerIntent` with `mode: "rest"` for `dev.aquilon.fitnesstimer`, then run a `#if DEBUG`, non-discoverable `TimerStatusIntent` (new) that returns the status, and assert `"running"`. GREEN: add the debug intent.
7. Add the watch registration and confirm the watch build.
8. If the product owner chooses option (b) for "Start rest": RED test in `FitnessTimerTests/TimerSessionTests.swift` that a Rest-mode start from the intent reaches the recovery countdown; GREEN with the smallest `TimerSession` change.
9. REFACTOR: delete any duplicated validation. The throwing initializer stays the single source of errors.

### Verification

- `swiftformat --lint .`, `swiftlint lint --strict`, targeted tests locally; the full `Scripts/verify.sh` gate runs in Xcode Cloud.
- Shortcuts app on the simulator: all actions appear under FIT TMR and run.
- Spotlight: type "FIT TMR"; the App Shortcuts appear in the order chosen.
- Siri on a physical iPhone: "Start rest in FIT TMR" opens the app and starts Rest mode. Try "fit timer" as the spoken name. Repeat in at least Spanish, German, Japanese and Russian. Record each result.
- Apple Watch on a physical device: the watch Shortcuts app lists the actions; Siri runs them. Record a decline of the "Turn on shortcuts with Siri" prompt as a known one-way state.
- Cannot verify on a simulator: Siri recognition quality and the watch Siri opt-in prompt. Report them as not verified until a device run.

## Research

### Platform availability

- `AppIntent`, `AppEnum`, `AppShortcutsProvider`, `AppDependencyManager`: iOS 16, watchOS 9 and later.
- `supportedModes` / `IntentModes`: iOS 26, watchOS 26 and later. `openAppWhenRun` is deprecated in iOS 26.
- `AppIntentsTesting`: iOS 27, watchOS 27 and later; tests live in a UI testing bundle.
- App schemas, entity schemas and view annotations: the 27 releases. No workout or timer schema domain was found. Check the app schema domains list before relying on natural language without phrases. The Siri HIG (revised June 2026) says apps outside the schema domains use App Shortcuts.
- Up to 10 App Shortcuts per app (HIG: App Shortcuts).

### Entitlements, capabilities and Info.plist keys

- No entitlement. The `com.apple.developer.siri` entitlement is for SiriKit, not App Intents.
- Optional: `NSAppIconActionTintColorName`, `NSAppIconComplementingColorNames`, `INAlternativeAppNames`.

### App Review and policy notes

- Guideline 2.5.11 (SiriKit and Shortcuts): register only intents the app can handle, keep vocabulary related to the app, resolve requests directly without ads.
- Apple may extract anonymized App Shortcut phrases to train models (stated on the `AppShortcutsProvider` page).
- Every App Shortcut phrase must contain the app name. Apple DTS confirmed in September 2025 that Xcode 26 rejects phrases without it on iOS 26.
- The product policy stays foreground only. The App Store text must say that a Siri start opens the app.

### Open questions

- Does `@Dependency` resolve inside a unit-test process without the App Intents runtime? Unknown; check in step 2.
- Does Siri recognize "FIT TMR" reliably in each of the 11 languages? Unknown; test on a device.
- Both bundles use `PRODUCT_MODULE_NAME = FitnessTimer` and would share intent type names. Does this cause a conflict? Unknown; check the watch `Metadata.appintents` output.
- One shared `AppShortcutsProvider` for both apps, or a separate watch provider? The forum report of watch Siri failures used separate providers. Test both on a device.
- "Start rest" behaviour: option (a) or (b) above. Product decision.
- Which `IntentModes` do controls honour when the intent also runs from a widget extension? See [controls](controls.md).

### Sources

- [HIG: Siri](https://developer.apple.com/design/human-interface-guidelines/siri) (read through the page data, 2026-10-31)
- [HIG: App Shortcuts](https://developer.apple.com/design/human-interface-guidelines/app-shortcuts) (up to 10 App Shortcuts; phrase guidance)
- [HIG: Action button](https://developer.apple.com/design/human-interface-guidelines/action-button) (Clock "Set Timer" example)
- [Accelerating app interactions with App Intents (Trails sample)](https://developer.apple.com/documentation/appintents/acceleratingappinteractionswithappintents)
- [StartWorkoutIntent protocol](https://developer.apple.com/documentation/appintents/startworkoutintent), [PauseWorkoutIntent](https://developer.apple.com/documentation/appintents/pauseworkoutintent), [ResumeWorkoutIntent](https://developer.apple.com/documentation/appintents/resumeworkoutintent) (name collisions)
- [App Shortcut phrases require the app name (Apple Developer Forums, DTS reply)](https://developer.apple.com/forums/thread/799864)
- [App Shortcuts (Apple): available "as soon as someone installs your app"](https://developer.apple.com/documentation/appintents/app-shortcuts)
- [AppShortcutsProvider](https://developer.apple.com/documentation/appintents/appshortcutsprovider)
- [AppEnum](https://developer.apple.com/documentation/appintents/appenum)
- [supportedModes](https://developer.apple.com/documentation/appintents/appintent/supportedmodes)
- [openAppWhenRun (deprecated)](https://developer.apple.com/documentation/appintents/appintent/openappwhenrun)
- [AppDependencyManager](https://developer.apple.com/documentation/appintents/appdependencymanager)
- [App Intents Testing framework](https://developer.apple.com/documentation/appintentstesting) and [Testing your App Intents code](https://developer.apple.com/documentation/appintentstesting/testing-your-app-intents-code)
- [WWDC26 295: Validate your App Intents adoption with AppIntentsTesting](https://developer.apple.com/videos/play/wwdc2026/295/)
- [WWDC26 240: Build intelligent Siri experiences with App Schemas](https://developer.apple.com/videos/play/wwdc2026/240/)
- [WWDC26 App Schemas write-up with view annotation sample (secondary)](https://dev.to/arshtechpro/wwdc-2026-build-intelligent-siri-experiences-with-app-schemas-102o)
- [Adding interactivity to widgets and Live Activities (which process runs perform())](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities)
- [watchOS App Shortcuts Siri opt-in thread (separate providers)](https://developer.apple.com/forums/thread/840647)
- [Performing widget intents in the app process (engineered.at)](https://engineered.at/articles/performing-widget-intents-in-app-on-ios)
- [App Review Guidelines 2.5.11](https://developer.apple.com/app-store/review/guidelines/)
- [MultiTimer: how to set a timer with Siri](https://help.multitimer.net/how-tos-for-ios/how-to-set-a-timer-with-siri)
- [MacStories: Streaks 4 adds Siri Shortcuts](https://www.macstories.net/reviews/streaks-4-adds-ipad-support-timed-tasks-healthkit-improvements-and-siri-shortcuts/)
- [Just Timers (App Store)](https://apps.apple.com/us/app/just-timers/id1453573845)
- [BGR: set a timer without opening the app](https://bgr.com/2208560/iphone-screen-set-timer-without-opening-app-how/)
