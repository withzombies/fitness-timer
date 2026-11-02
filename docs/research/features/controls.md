# Controls in Control Center and on the Lock Screen

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Do | iPhone, iPad | Large | [App Intents](app-intents-siri.md), [Stored settings](stored-settings.md) (done; must move to a shared container) | None |

## Executive summary

An athlete can add a "Start Rest" or "Start last workout" button to Control Center or to the Lock Screen. One tap opens FIT TMR and the timer starts.

Between sets, the person wants the timer now, with chalky hands and a high heart rate. Today they unlock the phone, find FIT TMR, pick the mode and tap START. Lifters who rest between sets and athletes who repeat the same workout each day have this problem most.

We recommend this work after [App Intents](app-intents-siri.md). Ship two buttons first. It is more than a week, because it adds the app's first extension (a small separate program that the system runs) and a shared storage area. Later, [Live Activities](live-activities.md) and [widgets](widgets.md) reuse both. It keeps the "foreground only" rule: each button opens FIT TMR. The open decisions: what "Start Rest" does (see [App Intents](app-intents-siri.md)) and whether a later Pause/Resume switch is worth it.

The largest risk is the gap between what Apple recommends and our rule. Apple prefers controls that act without opening the app. FIT TMR must open to play its cues and keep the screen awake. So our controls are fast launchers, not remote controls. A Pause/Resume switch is not possible until the app can share a running workout with the extension.

## Design guidance

- **Where it appears.** The person adds a control from the controls gallery: press and hold an empty area of Control Center, or customize the Lock Screen. The same controls can go on the [Action button](action-button.md). FIT TMR cannot add them by itself.
- **The two controls.**
  - **Start Rest:** starts Rest mode with the stored rest time (90 seconds by default).
  - **Start last workout:** starts the mode that was last selected, with its stored setup.
- **What the system shows.** The system draws the control from a symbol, a title and a tint. On the Lock Screen it shows only the symbol. In Control Center it shows the symbol and, at larger sizes, the title. So the symbol alone must say what the control does.
- **Symbols.** Do not use `pause.circle` (the Rest mode symbol in the app) on its own: on the Lock Screen it reads as "pause". Proposed: `timer` for Start Rest and `play.circle` for Start last workout. A designer confirms with the SF Symbols app.
- **Tint.** Orange `#FF6B1A` (the work colour and app accent). The system applies the tint; FIT TMR draws no custom view.
- **States.**
  - *Gallery (before it is added):* the title and symbol from the preview. Add a placeholder subtitle such as "Opens FIT TMR".
  - *Before start:* tap → FIT TMR opens on the running screen with the three-second lead-in.
  - *Running:* tap → FIT TMR opens on the running workout. It never restarts it. In Rest mode during work, "Start Rest" starts the recovery (same as the in-app button).
  - *Paused:* tap → FIT TMR opens on the paused workout. The person taps Resume in the app.
  - *Finished:* tap → a new workout starts.
  - *Locked phone:* opening an app needs the passcode or Face ID. The person sees the system unlock prompt, then the timer. Check this on a device.
  - *Unavailable:* "Start last workout" with no stored mode opens FIT TMR at setup with a short message. There is no permission to deny.
- **Copy (String Catalog, all 11 languages).** Apple asks for verb-first labels of three words or fewer.

  | Key | en | es | de | fr | it | pt-BR | ru | ja | ko | zh-Hans | zh-Hant |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | Start Rest (exists) | Start Rest | Descansar | Erholung starten | Passer au repos | Avvia recupero | Descansar | Начать отдых | 休憩開始 | 휴식 시작 | 开始休息 | 開始休息 |
  | Start last workout (new, draft) | Start last workout | Iniciar último entrenamiento | Letztes Workout starten | Lancer la dernière séance | Avvia ultimo allenamento | Iniciar último treino | Начать последнюю тренировку | 前回のワークアウトを開始 | 마지막 운동 시작 | 开始上次训练 | 開始上次訓練 |
  | Opens FIT TMR (new, draft) | Opens FIT TMR | Abre FIT TMR | Öffnet FIT TMR | Ouvre FIT TMR | Apre FIT TMR | Abre o FIT TMR | Открывает FIT TMR | FIT TMRを開きます | FIT TMR 열기 | 打开 FIT TMR | 打開 FIT TMR |

  New entries are drafts and need native review. Long translations (Spanish, Russian) may be cut by the system at small sizes; check them in Control Center.
- **FIT TMR visual language.** Controls use system templates; there is no custom layout, font or background. The visual link to FIT TMR is the orange tint and the moment the app opens: near-black `#0B0B0C`, chalk `#F4F2EE`, Barlow Condensed digits, orange work and blue `#4DA3FF` rest.
- **Accessibility.** The title is the VoiceOver label; make it the full action ("Start Rest"), not a symbol name. The system handles Dynamic Type and Reduce Motion. The control carries no information in colour.
- **iPhone and iPad.** Both get the same controls. iPad has no Action button. Apple Watch has its own controls; see [watch controls](watch-controls.md).
- **What not to do.** No control that only opens FIT TMR (the app icon does that). No Pause/Resume switch until the extension can read a running workout. No custom views. Do not promise that a control works without opening the app.
- **Human Interface Guidelines:** [Controls](https://developer.apple.com/design/human-interface-guidelines/controls).

## Background

### What this feature enables

- **Rest between heavy sets.** A powerlifter racks the bar, swipes down Control Center and taps "Start Rest". FIT TMR opens and the recovery countdown starts.
- **The daily workout.** A CrossFit athlete does the same EMOM each morning. She taps "Start last workout" on the Lock Screen. After Face ID, FIT TMR opens and the lead-in starts.
- **iPad on the wall.** A coach adds "Start last workout" to the iPad Control Center to restart the class timer without finding the app.

**The Apple technology in plain words.** A *control* is a small button or switch that the system draws in Control Center, on the Lock Screen and on the Action button. The app gives only a title, a symbol and a colour. A *button* runs one action. A *toggle* switches between two states, such as on and off. The action is an App Intent (see [App Intents](app-intents-siri.md)). Controls live in a *widget extension*: a separate small program that the system runs, not the app itself. The system asks the extension what to show; the app asks the system to refresh the control when its state changes. A control can open the app at a given place. An *App Group* is a shared storage area that the app and its extensions can both read. Controls need iOS 18 or later; FIT TMR requires iOS 26.

### How other apps do it

- **Apple Clock (Timer control).** People add Timer to Control Center. Press and hold the tile to choose one of twelve durations, from 1 minute to 2 hours, and start it, even on a locked phone. A Pause button on the tile pauses it. Only one timer runs this way ([BGR](https://bgr.com/2208560/iphone-screen-set-timer-without-opening-app-how/)).
  - Works: the timer starts without the app and the tile shows state.
  - Copy: a short fixed set of choices. Avoid: we cannot pause from the tile, because our workout lives in the app.
- **Timeris (multi timer).** Offers iOS 18 Control Center controls to manage timers and stopwatches "with just a tap" without opening the app, plus interactive Lock Screen widgets, Shortcuts and a Live Activity ([App Store](https://apps.apple.com/be/app/timeris-multi-timer-widgets/id6479334946?l=nl)).
  - Works: controls, widgets and Live Activity share one set of actions.
  - Copy: build actions once and reuse them on every surface.
- **Prime Timer.** "Control Buttons to start or stop your timer right from Control Center or with your iPhone's Action Button", Siri voice commands and a Lock Screen Live Activity with a progress bar. A release note fixes a Live Activity that "go blank and occupy the entire Dynamic Island" ([App Store](https://apps.apple.com/cd/app/prime-timer-just-one-button/id6753709271)).
  - Works: one control serves Control Center and the Action button.
  - Avoid: shipping system-surface features without a device check; the blank-island bug shows the risk.
- **Apple sample "Emoji Rangers".** Controls, interactive widgets and Live Activities in one widget extension (earlier research). It is the reference layout for one shared extension.

**Lessons for FIT TMR**

- Use buttons, not toggles, until a running workout can be shared with the extension.
- One control can serve Control Center, the Lock Screen and the Action button. Design it for the Lock Screen first, where only the symbol shows.
- Put controls, widgets and the Live Activity in one extension.
- Test every control on a device before release.

### Why we would do it

- One tap from the Lock Screen to start a rest matches the gym use case.
- The controls reuse the intents from [App Intents](app-intents-siri.md). The new code is the templates and a small state reader.
- The extension and the shared storage are also the base for [Live Activities](live-activities.md) and [widgets](widgets.md).

### Why we might not

- The project has no extension, no App Group and no entitlements file today. All three are new and must work in Xcode Cloud signing.
- The workout lives in app memory. A control cannot pause it from the extension. A switch that must open the app is a poor control.
- "Start last workout" needs the stored setup in the shared storage. Today the store uses the app's own storage, which an extension cannot read (see [stored settings](stored-settings.md)).
- Known problems in Apple Developer Forums: `perform()` never ran when an intent had an unresolved parameter, because controls cannot ask for input; the app did not open from a configuration intent until the intent file was in both targets; opening the app from a control was unstable in iOS 18 betas and the release candidate.
- Apple's guidance favours controls that work without opening the app. Ours always open it.

### How it fits FIT TMR today

- No extension, no App Group, no `.entitlements` file and no App Intents. `Configuration/Shared.xcconfig` sets `LM_SKIP_METADATA_EXTRACTION = YES`.
- `FitnessTimer/Persistence/WorkoutStore.swift`: `UserDefaultsWorkoutStore(defaults:)` defaults to `UserDefaults.standard`. Its comment says to pass an App Group suite when an extension needs the data. `makeWorkoutStore(_:)` chooses the store from a `LaunchOptions` value.
- `FitnessTimer/Persistence/WorkoutLibrary.swift` keeps `selectedMode` and each mode's last configuration; "Start last workout" reads them.
- `TimerSession` (`FitnessTimer/Timing/TimerSession.swift`) lives only in app memory.
- `WorkoutConfiguration.defaults(for:)` in `FitnessTimer/Domain/WorkoutConfiguration.swift` gives Rest mode 90 seconds of rest.

## Technical plan

### Changes to this repository

- `FitnessTimer.xcodeproj/project.pbxproj`: new target `FitnessTimerWidgets` (new, iOS app extension, bundle ID `dev.aquilon.fitnesstimer.widgets`, checked-in `Configuration/FitnessTimerWidgets-Info.plist` (new) with `NSExtension.NSExtensionPointIdentifier` = `com.apple.widgetkit-extension`), embedded in `FitnessTimer` and built by the shared scheme. Sources: `FitnessTimerWidgets/` (new) plus the intent files from `FitnessTimer/Intents/` (new) and `FitnessTimer/Domain/`. [Live Activities](live-activities.md) and [widgets](widgets.md) share this target.
- App Groups: `Configuration/FitnessTimer.entitlements` and `Configuration/FitnessTimerWidgets.entitlements` (both new) with `com.apple.security.application-groups: [group.dev.aquilon.fitnesstimer]`; set `CODE_SIGN_ENTITLEMENTS` on each target. Automatic signing must create the group for team `ZHKQWG3G6W`; confirm this in Xcode Cloud. [Watch controls](watch-controls.md) add the watch targets.
- `FitnessTimer/Persistence/WorkoutStore.swift`: make `makeWorkoutStore(_:)` build `UserDefaultsWorkoutStore(defaults: UserDefaults(suiteName: "group.dev.aquilon.fitnesstimer"))` (see [stored settings](stored-settings.md)). Do not add a second store. Decide whether to copy existing `UserDefaults.standard` values once; the user instructions allow no migration code, so this is a product choice.
- `FitnessTimer/Services/ControlStatePublisher.swift` (new): a small `@MainActor` adapter that writes `isRunning` to the shared defaults behind a `ControlStateStoring` protocol (new) and calls `ControlCenter.shared.reloadControls(ofKind:)` when `session.status` changes. Create it in `FitnessTimer/App/FitnessTimerApp.swift`. Needed only for state-aware controls; leave it out of the first slice if both controls stay stateless.
- `FitnessTimerWidgets/FitnessTimerWidgetBundle.swift` (new): `@main struct ... : WidgetBundle`.
- `FitnessTimerWidgets/StartRestControl.swift` (new): `ControlWidgetButton(action: StartRestIntent())` in a `StaticControlConfiguration`, kind `dev.aquilon.fitnesstimer.control.startRest`.
- `FitnessTimerWidgets/StartLastWorkoutControl.swift` (new): button with `StartLastWorkoutIntent` (from [App Intents](app-intents-siri.md)), `supportedModes = .foreground(.immediate)`.
- `LM_SKIP_METADATA_EXTRACTION` must already be gone (see [App Intents](app-intents-siri.md)).
- Add the new strings to `FitnessTimer/Resources/Localizable.xcstrings` with reviewed translations for all 11 languages.

### Steps

1. Move the store to the App Group (see [stored settings](stored-settings.md)) and land the intents from [App Intents](app-intents-siri.md).
2. RED: `FitnessTimerTests/StartLastWorkoutIntentTests.swift` (new), if not already covered by the App Intents work. With an `InMemoryWorkoutStore` that has a selected EMOM setup, `perform()` starts the session with that configuration. With no selected mode, `perform()` returns a dialog and the status stays `.ready`. GREEN: implement the intent.
3. Add the extension target, the entitlements files and the `WidgetBundle` in `FitnessTimer.xcodeproj/project.pbxproj`. Run the fast checks. Bootstrap configuration needs no artificial test.
4. Add the two controls.
5. Only if a state-aware control is added later: RED `FitnessTimerTests/ControlStatePublisherTests.swift` (new) with a fake `ControlStateStoring` that records writes. Start a session with `ManualTimerClock` from `FitnessTimerTests/SessionFixture.swift`; assert one write with `isRunning == true`. Pause; assert `isRunning == false`. GREEN: implement the publisher with `withObservationTracking` or an explicit call where the status changes. Keep `TimerSession.init` unchanged if possible.
6. REFACTOR: delete any state reads that now come from the store; keep one source of truth.

### Verification

- `swiftformat --lint .`, `swiftlint lint --strict`, targeted tests locally; the full `Scripts/verify.sh` gate runs in Xcode Cloud.
- Simulator (iOS 26 or later): add both controls from the Control Center gallery. Tap "Start Rest": the app opens and Rest mode runs. Tap "Start last workout" with a clean store: the app opens at setup with the message. Lock the simulator and place a control on the Lock Screen.
- Check every language at the largest Control Center size for cut-off titles.
- Device: confirm the unlock prompt when a control opens the app from a locked phone.
- Cannot verify on a simulator: App Group provisioning under Xcode Cloud.

## Research

### Platform availability

- `ControlWidget`, `ControlWidgetButton`, `ControlWidgetToggle`, `StaticControlConfiguration`, `AppIntentControlConfiguration`, `ControlValueProvider`: iOS 18 and later.
- Two templates only: button and toggle. The content is a title, a symbol and a tint; custom views are not supported.
- `ControlValueProvider` supplies `previewValue` (synchronous, for the gallery) and `currentValue()` (asynchronous). The system asks for the state again after `perform()` returns, so `perform()` must save all state first.
- To open the app, use an `OpenIntent` or a foreground `supportedModes` value. Apple states that the intent must be a member of both the app target and the widget extension.
- `ControlCenter.shared.reloadControls(ofKind:)` refreshes a control. Push reloads through `ControlPushHandler` exist but are not needed.
- HIG: controls can require authentication and can redact their title and value on a locked device. Neither is needed for a timer.

### Entitlements, capabilities and Info.plist keys

- App Groups capability on the app and the extension, through checked-in entitlements files and native target signing settings.
- Extension Info.plist: `NSExtension` with `NSExtensionPointIdentifier` `com.apple.widgetkit-extension`.
- Privacy manifest: `FitnessTimer/Resources/PrivacyInfo.xcprivacy` declares UserDefaults reason `CA92.1` today. App Group defaults need reason `1C8F.1` as well (see [stored settings](stored-settings.md)). Check whether the extension bundle needs its own privacy manifest when it reads the defaults (not verified).
- No Siri entitlement. No background modes.

### App Review and policy notes

- Guideline 2.5.16: widgets and extensions must relate to the app's content and function.
- Guideline 4.4: disclose extensions in the marketing text; no ads or purchases in extensions.
- Product policy: controls open the app. Documentation must not imply background timing or phone/watch synchronization.

### Open questions

- Does a control intent with `supportedModes = [.background, .foreground(.dynamic)]` run `perform()` in the app process? Apple's interactivity article lists only `openAppWhenRun == true`, `AudioPlaybackIntent`, `ForegroundContinuableIntent`, `LiveActivityIntent` and `PushToTalkTransmissionIntent` as app-process cases. Unknown; test on a device before any Pause/Resume toggle.
- Does a locked iPhone show the unlock prompt before the app opens from a control? Expected yes; confirm on a device.
- Copy existing settings from `UserDefaults.standard` to the App Group once, or start fresh? Product decision.

### Sources

- [HIG: Controls](https://developer.apple.com/design/human-interface-guidelines/controls) (read through the page data, 2026-10-31)
- [Controls collection (placement rules)](https://developer.apple.com/documentation/widgetkit/controls-collection)
- [Creating controls to perform actions across the system](https://developer.apple.com/documentation/widgetkit/creating-controls-to-perform-actions-across-the-system)
- [ControlWidgetButton](https://developer.apple.com/documentation/widgetkit/controlwidgetbutton)
- [WWDC24 10157: Extend your app's controls across the system (transcript index)](https://nonstrict.eu/wwdcindex/wwdc2024/10157/)
- [Adding interactivity to widgets and Live Activities (process model)](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities)
- [Forum: AppIntent perform not invoked from ControlWidget](https://developer.apple.com/forums/thread/789371)
- [Forum: ControlConfigurationIntent won't open the app](https://developer.apple.com/forums/thread/759794)
- [Forum: Open specific screen after control tap fails on iOS 18 RC](https://developer.apple.com/forums/thread/763692)
- [Forum: How to create a ControlWidget button that opens my app](https://developer.apple.com/forums/thread/819995)
- [Apple sample: Emoji Rangers](https://developer.apple.com/documentation/widgetkit/emoji-rangers-supporting-live-activities-interactivity-and-animations)
- [App Review Guidelines 2.5.16 and 4.4](https://developer.apple.com/app-store/review/guidelines/)
- [BGR: set a timer without opening the app](https://bgr.com/2208560/iphone-screen-set-timer-without-opening-app-how/)
- [Timeris (App Store)](https://apps.apple.com/be/app/timeris-multi-timer-widgets/id6479334946?l=nl)
- [Prime Timer (App Store)](https://apps.apple.com/cd/app/prime-timer-just-one-button/id6753709271)
