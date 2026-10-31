# App Intents, Siri, Shortcuts and Spotlight

App Intents lets FIT TMR expose workout actions to Siri, the Shortcuts app, Spotlight and the Action button. The same `AppIntent` types later drive Control Center controls, widget buttons and Live Activity buttons. Recommendation: **Do**. It needs no new product constraint, it keeps the foreground-only policy, and it is a prerequisite for the controls and widgets documents.

## What

- A small intent set in the app target: `StartWorkoutIntent` (parameters `mode: WorkoutMode`, `workSeconds`, `restSeconds`, `rounds`), `PauseWorkoutIntent`, `ResumeWorkoutIntent`, `ResetWorkoutIntent`, `AddRoundIntent`, `StartRestIntent`.
- `WorkoutMode` conforms to `AppEnum`. It already has a `String` raw value and is `CaseIterable` and `Sendable`, which `AppEnum` requires (`RawValue: LosslessStringConvertible`).
- One `AppShortcutsProvider` per app bundle with spoken phrases. Each phrase must contain `\(.applicationName)`. Apple DTS confirmed in September 2025 that Xcode 26 rejects phrases without it on iOS 26. People say "Start rest in FIT TMR".
- App Shortcuts appear in Spotlight and in the Shortcuts app with zero setup after `updateAppShortcutParameters()` runs at launch.
- Intents reach the live `TimerSession` through `@Dependency`, registered with `AppDependencyManager.shared.add(dependency:)` in `App.init`.

## Why

- Hands are busy in a gym. Voice start of a rest timer is the most useful case.
- The six intents become actions in the Shortcuts app. People can chain them with other apps.
- Controls, widgets and Live Activities all take an `AppIntent` as their action. Building the intents first avoids duplicate code later.
- Parameter validation reuses the throwing `WorkoutConfiguration` initializer. No new validation code.
- iOS 27 adds `AppIntentsTesting`. Tests run intents out of process through the real App Intents stack, which fits the test-first rule.

## Why not

- "FIT TMR" is not a natural spoken word. Siri recognition of the name is unverified.
- `TimerSession` lives in app memory. If the system ended the app process, Pause, Resume, Add Round and Start Rest have nothing to act on. They must return a dialog such as "No workout is running".
- Background cues are not allowed by the product policy. `StartWorkoutIntent` must open the app, so it cannot run silently from Shortcuts.
- `AppIntentsTesting` is iOS 27 and later. The project deployment target is iOS 26, so those tests run only on iOS 27 simulators.
- watchOS Siri reliability: one developer with separate phone and watch providers reported that the watch transcribed the phrase but never ran the intent. Apple asked for a Feedback report.

## How

### Changes to this repository

- `Configuration/Shared.xcconfig`: remove `LM_SKIP_METADATA_EXTRACTION = YES`. The App Intents metadata processor must run. No public Apple documentation describes this setting; only the project comment does.
- `FitnessTimer/Intents/WorkoutMode+AppEnum.swift` (new): `extension WorkoutMode: AppEnum` with `typeDisplayRepresentation` and `caseDisplayRepresentations`. Keep `FitnessTimer/Domain/WorkoutConfiguration.swift` free of `import AppIntents` so `swift test` on macOS stays pure.
- `FitnessTimer/Intents/StartWorkoutIntent.swift` (new): `@Parameter` properties, `static let supportedModes: IntentModes = .foreground(.immediate)`, `@MainActor func perform()`.
- `FitnessTimer/Intents/WorkoutControlIntents.swift` (new): Pause, Resume, Reset, AddRound, StartRest. Use `supportedModes = [.background, .foreground(.dynamic)]` for Pause, Reset and AddRound; use `.foreground(.immediate)` for Resume and StartRest because cues and keep-awake need the foreground. `openAppWhenRun` is deprecated on iOS 26; do not use it.
- `FitnessTimer/Intents/FitnessTimerShortcuts.swift` (new): `AppShortcutsProvider` with phrases such as `"Start \(\.$mode) in \(.applicationName)"` and `"Start rest in \(.applicationName)"`. Keep between two and five shortcuts.
- `FitnessTimer/App/FitnessTimerApp.swift`: add `init()` that calls `AppDependencyManager.shared.add(dependency: session)` and `FitnessTimerShortcuts.updateAppShortcutParameters()`.
- `FitnessTimerWatch/WatchShortcuts.swift` (new): a second `AppShortcutsProvider` for the watch bundle. `FitnessTimerWatch/FitnessTimerWatchApp.swift`: same registration in `init()`. Review native synchronized-folder membership in `FitnessTimer.xcodeproj/project.pbxproj` so only watch-compatible intent files compile into the watch target.
- `FitnessTimerIntentTests/` (new) and a UI testing target in `FitnessTimer.xcodeproj/project.pbxproj`: `AppIntentsTesting` tests. Same team `ZHKQWG3G6W` as the app.
- Optional the checked-in app Info.plist keys: `NSAppIconActionTintColorName`, `NSAppIconComplementingColorNames`, `INAlternativeAppNames`.
- No entitlement is required for App Intents or App Shortcuts.

### Steps

1. RED: add `FitnessTimerTests/WorkoutModeAppEnumTests.swift` (new). Assert that `WorkoutMode.caseDisplayRepresentations` has one entry for every `WorkoutMode.allCases` value and that each title equals `mode.title`. The test does not compile. GREEN: add the `AppEnum` extension. REFACTOR: none.
2. RED: add `FitnessTimerTests/StartWorkoutIntentTests.swift` (new). Build a `TimerSession` with a fake `TimerClock`, fake `CuePlaying` and fake `ScreenAwakeControlling` (the doubles already in `TimerSessionTests.swift`). Register it with a standalone or the shared `AppDependencyManager`. Set `mode = .emom`, `workSeconds = 60`, `rounds = 10`, call `try await intent.perform()`, assert `session.status == .running` and `session.configuration.mode == .emom`. Add a second test: `workSeconds = 0` throws `ConfigurationError.invalidDuration`. GREEN: implement `perform()` as `session.start(try WorkoutConfiguration(mode:workSeconds:restSeconds:rounds:))`. If `@Dependency` cannot resolve in a unit test, state this in `context.md` and cover `perform()` with `AppIntentsTesting` instead.
3. RED: tests for the control intents. `PauseWorkoutIntent` on a ready session returns a dialog and leaves `status == .ready`. On a running session it sets `.paused`. Repeat for Resume, Reset, AddRound (asserts `countedRounds`) and StartRest. GREEN: thin `perform()` bodies that call the existing `TimerSession` methods.
4. Add the `AppShortcutsProvider` and the `App.init` registration. Remove `LM_SKIP_METADATA_EXTRACTION`. Run the full verify script. The build log must show `appintentsmetadataprocessor` and the app bundle must contain `Metadata.appintents`.
5. Add the watch provider and watch registration.
6. RED: `FitnessTimerIntentTests/StartWorkoutIntentUITests.swift` (new) using `IntentDefinitions(bundleIdentifier: "dev.aquilon.fitnesstimer")`. Call `definitions.intents["StartWorkoutIntent"].makeIntent(mode: "rest", workSeconds: 0, restSeconds: 90, rounds: 1).run()`. Then run a `#if DEBUG`, `isDiscoverable = false` `WorkoutStatusIntent` (new) that returns the status string, and assert `"running"`. GREEN: add the debug intent.
7. REFACTOR: delete any duplicated validation; the throwing initializer is the single source of errors.

### Verification

- `swiftformat --lint .`, `swiftlint lint --strict`, `Scripts/verify.sh`.
- Shortcuts app on simulator: all six actions appear under FIT TMR and run.
- Spotlight: type "FIT TMR"; the App Shortcuts tiles appear.
- Siri on a physical iPhone: "Start rest in FIT TMR" opens the app and starts Rest mode. Try "fit timer" as the spoken name and record the result.
- Apple Watch on a physical device: the watch Shortcuts app lists the actions; Siri runs them. Record a decline of the "Turn on shortcuts with Siri" prompt as a known one-way state.
- Cannot verify on simulator: Siri recognition quality and the watch Siri opt-in prompt.

## Research

### Platform availability

- `AppIntent`, `AppEnum`, `AppShortcutsProvider`, `AppDependencyManager`: iOS 16, watchOS 9 and later.
- `supportedModes` / `IntentModes`: iOS 26, watchOS 26 and later. `openAppWhenRun` is deprecated in iOS 26.
- `AppIntentsTesting`: iOS 27, watchOS 27 and later; tests live in a UI testing bundle.
- App Schemas, entity schemas and view annotations (`.appEntityIdentifier(_:)` per a secondary write-up): the 27 releases. No workout or timer schema domain was found; check the App schema domains list before relying on natural language without phrases.

### Entitlements, capabilities and Info.plist keys

- No entitlement. The `com.apple.developer.siri` entitlement is for SiriKit, not App Intents.
- Optional: `NSAppIconActionTintColorName`, `NSAppIconComplementingColorNames`, `INAlternativeAppNames`.

### App Review and policy notes

- Guideline 2.5.11 (SiriKit and Shortcuts): register only intents the app can handle, keep vocabulary related to the app, resolve requests directly without ads.
- Apple may extract anonymized App Shortcut phrases to train models (stated on the `AppShortcutsProvider` page).
- The product policy stays foreground-only. Document that Siri start opens the app.

### Comparable implementations

- Apple sample "Accelerating app interactions with App Intents" (Trails): `AppShortcutsProvider` with `\(.applicationName)` phrases, `SiriTipView`, Spotlight entities, Action button on Apple Watch Ultra. https://developer.apple.com/documentation/appintents/acceleratingappinteractionswithappintents
- MultiTimer: Siri commands control a whole interval timer; the help page states Siri cannot address single intervals. https://help.multitimer.net/how-tos-for-ios/how-to-set-a-timer-with-siri
- Interval Timer for Tasks: Siri and Shortcuts support plus a standalone Apple Watch app. https://apps.apple.com/us/app/interval-timer-for-tasks/id1455772101

### Open questions

- Does `@Dependency` resolve inside an XCTest process without the App Intents runtime? Unknown; check in step 2.
- Does Siri recognize "FIT TMR" reliably? Unknown; test on device.
- Do `PRODUCT_MODULE_NAME: FitnessTimer` on both bundles and identical intent type names cause any conflict? Unknown; check the watch `Metadata.appintents` output.
- Which `IntentModes` do controls honor when the intent also runs from a widget extension? See `controls-action-button.md`.

### Sources

- [App Shortcut phrases require the app name (Apple Developer Forums, DTS reply)](https://developer.apple.com/forums/thread/799864)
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
- [Trails sample code](https://developer.apple.com/documentation/appintents/acceleratingappinteractionswithappintents)
