# Controls, Lock Screen, Action button and watchOS controls

Controls are WidgetKit templates that people place in Control Center, on the Lock Screen, on the iPhone Action button and, since watchOS 26, in the watch Control Center, the Smart Stack and the Apple Watch Ultra Action button. Each control runs an `AppIntent`. Recommendation: **Do after App Intents**. Ship two button controls first ("Start Rest", "Start last workout"). Defer a Pause/Resume toggle until the app can report a running session outside its own process.

## What

- `ControlWidget` types in a widget extension, listed in a `WidgetBundle`.
- Two templates only: `ControlWidgetButton` (stateless, fire-and-forget) and `ControlWidgetToggle` (two states, action is a `SetValueIntent`). The content is a `Label`, title, symbol and tint. Custom views are not supported; the system renders the templates.
- `StaticControlConfiguration` for a fixed control. `AppIntentControlConfiguration` plus `AppIntentControlValueProvider` for a control that people configure, for example a preset picker.
- `ControlValueProvider` supplies `previewValue` (synchronous, for the gallery) and `currentValue()` (asynchronous). The extension reads shared state from an App Group container.
- An `OpenIntent` or a foreground `supportedModes` value opens the app. The intent file must be a member of both the app target and the extension target.
- `ControlCenter.shared.reloadControls(ofKind:)` refreshes a control after state changes.
- watchOS 26: iPhone controls appear on the watch automatically and run on the iPhone, except controls that bring the iPhone app to the foreground. Watch-app controls use the same API in a watchOS widget extension and run on the watch. If both apps offer controls, the watch shows only the watch-app controls.

## Why

- One tap from the Lock Screen or Action button to start a rest timer matches the gym use case.
- Controls reuse the intents from `app-intents-siri.md`; the new code is templates and a value provider.
- The Ultra Action button and watch Control Center give the independent watch app a fast start without a complication.

## Why not

- A widget extension target, an App Group and entitlements files are new to this project. Today there is no extension, no App Group and no `.entitlements` file.
- `TimerSession` is in memory in the app process. A control cannot pause it from the extension process. A toggle whose action must open the app is a poor control, and such controls do not appear on the watch.
- "Start last workout" needs the last `WorkoutConfiguration` to be stored in the App Group. Settings and sessions are in memory only today. Storing one configuration is a product decision.
- Known pitfalls from Apple Developer Forums: `perform()` never ran when an intent had an unresolved parameter, because controls cannot prompt; `openAppWhenRun` was ignored on configuration intents until the intent file was added to both targets; opening the app from a control was unstable in iOS 18 betas and the RC.

## How

### Changes to this repository

- `FitnessTimer.xcodeproj/project.pbxproj`: new target `FitnessTimerWidgets` (new, iOS app extension, bundle ID `dev.aquilon.fitnesstimer.widgets`, checked-in extension Info.plist with `NSExtension.NSExtensionPointIdentifier` = `com.apple.widgetkit-extension`), embedded in `FitnessTimer`. Sources: `FitnessTimerWidgets/` (new) plus `FitnessTimer/Intents` and `FitnessTimer/Domain`.
- `FitnessTimer.xcodeproj/project.pbxproj`: new target `FitnessTimerWatchWidgets` (new, watchOS app extension, bundle `dev.aquilon.fitnesstimer.watchkitapp.widgets`), embedded in `FitnessTimerWatch`.
- `FitnessTimer.xcodeproj/project.pbxproj`: App Groups capability on `FitnessTimer`, `FitnessTimerWatch` and both new extensions with `com.apple.security.application-groups: [group.dev.aquilon.fitnesstimer]`. Create checked-in files under `Configuration/` and set `CODE_SIGN_ENTITLEMENTS` on each target as `persistence-presets.md` proposes. Automatic signing must create the group for team `ZHKQWG3G6W`; confirm this in Xcode Cloud too.
- Last configuration: read it from the `WorkoutStore` in the App Group that `persistence-presets.md` (Phase A) introduces. Do not add a second store.
- `FitnessTimer/Services/ControlStatePublisher.swift` (new): a small `@MainActor` adapter that writes `isRunning` to the same `UserDefaults(suiteName:)` behind a `ControlStateStoring` protocol (new) and calls `ControlCenter.shared.reloadControls(ofKind:)` when `session.status` changes. Create it in `FitnessTimer/App/FitnessTimerApp.swift`.
- `FitnessTimerWidgets/FitnessTimerWidgetBundle.swift` (new): `@main struct ... : WidgetBundle`.
- `FitnessTimerWidgets/StartRestControl.swift` (new): `ControlWidgetButton(action: StartRestIntent())` in a `StaticControlConfiguration`, kind `dev.aquilon.fitnesstimer.control.startRest`.
- `FitnessTimerWidgets/StartLastWorkoutControl.swift` (new): button with `StartLastWorkoutIntent` (new, in `FitnessTimer/Intents/`), `supportedModes = .foreground(.immediate)`, reading the stored configuration.
- `FitnessTimerWatchWidgets/` (new): the same two controls for the watch bundle.
- `LM_SKIP_METADATA_EXTRACTION` must already be gone (see `app-intents-siri.md`).

### Steps

1. Land Phase A of `persistence-presets.md` first (last configuration in the App Group) and the intents from `app-intents-siri.md`.
2. RED: `FitnessTimerTests/ControlStatePublisherTests.swift` (new). Use a fake `ControlStateStoring` that records writes. Start a session with a fake clock; assert one write with `isRunning == true`. Pause; assert `isRunning == false`. GREEN: implement the publisher with `withObservationTracking` or an explicit call from the places that mutate status. REFACTOR: keep `TimerSession.init` unchanged if possible.
3. RED: `FitnessTimerTests/StartLastWorkoutIntentTests.swift` (new). With a fake `WorkoutStore` that returns an EMOM configuration, `perform()` starts the session with that configuration. With an empty store, `perform()` returns a dialog and the status stays `.ready`. GREEN: implement the intent.
4. Add the extension targets, entitlements and `WidgetBundle` in `FitnessTimer.xcodeproj/project.pbxproj`. Run the verify script. No tests exist for bootstrap configuration.
5. Add the two controls. Add the watch extension with the same controls.
6. REFACTOR: delete any state reads from the app that now come from the store; one source of truth.

### Verification

- `swiftformat --lint .`, `swiftlint lint --strict`, `Scripts/verify.sh`.
- Simulator (iOS 26): add both controls from the Control Center gallery. Tap "Start Rest": the app opens and Rest mode runs. Tap "Start last workout" with no stored configuration: the app opens with a message. Lock the simulator and place a control on the Lock Screen.
- Device: assign "Start Rest" to the Action button (iPhone 15 Pro or later). Confirm the authentication prompt behavior when the device is locked.
- watchOS 26 simulator: the watch-app controls appear in the watch Control Center and Smart Stack gallery. The iPhone controls must not appear because they foreground the iPhone app.
- Apple Watch Ultra Action button: physical device only. Report it as unverified if no Ultra is available.
- Cannot verify on simulator: Action button, App Group provisioning under Xcode Cloud.

## Research

### Platform availability

- `ControlWidget`, `ControlWidgetButton`, `ControlWidgetToggle`, `StaticControlConfiguration`, `AppIntentControlConfiguration`, `ControlValueProvider`: iOS 18 and later; watchOS 26 and macOS 26 for `ControlWidgetButton`.
- watchOS 26 places controls in Control Center, the Smart Stack and the Ultra Action button. Controls and widgets are configurable on watch from watchOS 26.
- Push reloads through `ControlPushHandler` exist but are not needed here.

### Entitlements, capabilities and Info.plist keys

- App Groups capability on the app, watch app and both extensions, configured through checked-in entitlements files and native target signing settings.
- Extension Info.plist: `NSExtension` with `NSExtensionPointIdentifier` `com.apple.widgetkit-extension`.
- No Siri entitlement. No background modes.

### App Review and policy notes

- Guideline 2.5.16: widgets and extensions must relate to the app's content and function.
- Guideline 4.4: disclose extensions in the marketing text; no ads or purchases in extensions.
- Product policy: controls open the app. Documentation must not imply background timing or phone/watch synchronization.

### Comparable implementations

- Apple sample "Emoji Rangers": controls, interactive widgets and Live Activities in one widget extension. https://developer.apple.com/documentation/widgetkit/emoji-rangers-supporting-live-activities-interactivity-and-animations
- Timeris (multi timer): iOS 18 Control Center controls and Shortcuts support. https://apps.apple.com/be/app/timeris-multi-timer-widgets/id6479334946?l=nl
- Prime Timer: "Control Buttons" that start or stop the timer from Control Center plus Siri. https://apps.apple.com/cd/app/prime-timer-just-one-button/id6753709271

### Open questions

- Does a control intent with `supportedModes = [.background, .foreground(.dynamic)]` run `perform()` in the app process? Apple's interactivity article lists only `openAppWhenRun == true`, `AudioPlaybackIntent`, `ForegroundContinuableIntent`, `LiveActivityIntent` and `PushToTalkTransmissionIntent` as app-process cases. Unknown; test on device before designing a Pause/Resume toggle.
- Does the watch extension read the watch app's App Group container without extra setup? Both need the entitlement; confirm provisioning on a device.
- Human Interface Guidelines page for controls returned only a title through fetch; read it in a browser before naming and symbol choices.

### Sources

- [Creating controls to perform actions across the system](https://developer.apple.com/documentation/widgetkit/creating-controls-to-perform-actions-across-the-system)
- [Controls collection (placement rules including watchOS)](https://developer.apple.com/documentation/widgetkit/controls-collection)
- [ControlWidgetButton](https://developer.apple.com/documentation/widgetkit/controlwidgetbutton)
- [WWDC24 10157: Extend your app's controls across the system (transcript index)](https://nonstrict.eu/wwdcindex/wwdc2024/10157/)
- [WWDC25 334: What's new in watchOS 26 (transcript index)](https://nonstrict.eu/wwdcindex/wwdc2025/334/)
- [What's new in watchOS 26](https://developer.apple.com/watchos/whats-new)
- [Adding interactivity to widgets and Live Activities (process model)](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities)
- [Forum: AppIntent perform not invoked from ControlWidget](https://developer.apple.com/forums/thread/789371)
- [Forum: ControlConfigurationIntent won't open the app](https://developer.apple.com/forums/thread/759794)
- [Forum: Open specific screen after control tap fails on iOS 18 RC](https://developer.apple.com/forums/thread/763692)
- [Forum: How to create a ControlWidget button that opens my app](https://developer.apple.com/forums/thread/819995)
- [Human Interface Guidelines: Controls](https://developer.apple.com/design/human-interface-guidelines/controls)
- [App Review Guidelines 2.5.16 and 4.4](https://developer.apple.com/app-store/review/guidelines/)
