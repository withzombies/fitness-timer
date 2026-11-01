# Handoff between iPhone and iPad

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Not now | iPhone, iPad | Small | — | None (the "nothing leaves the device" privacy text changes) |

## Executive summary

Handoff would let you set up a workout on your iPhone and continue it on your iPad with one tap. The iPad opens FIT TMR with the same mode, times and rounds already set. You check it and tap START.

The gym problem is small: a coach plans a workout on the phone, then wants to run it on the gym iPad where everyone can see it. Today the coach sets the same two or three values again on the iPad, which takes a few seconds with the steppers.

Recommendation: **not now**. The work is small (one or two days), but the value is low and hard to prove:

- A FIT TMR setup is two or three numbers. [Presets](presets.md) already remove most repeat entry.
- Handoff works only when both devices use the same Apple Account, are near each other, and have Bluetooth, Wi-Fi and Handoff turned on. A shared gym iPad is often not on the coach's Apple Account; then Handoff does not appear. (This is our assumption about gyms, not measured.)
- People find Handoff only through a small banner in the App Switcher or an icon in the iPad Dock.
- It cannot be tested in a simulator, so every release needs a manual test on two physical devices.

Revisit when the app adds [App Intents](app-intents-siri.md) or other work that already describes the current setup to the system, because the same description can then power Handoff at almost no extra cost. The largest risk if we build it: people expect a running workout to move too. It must not; that is [live session sync](live-session-sync.md).

## Design guidance

This is proposed design for when the feature is reopened. Nothing is built.

- **Where it appears.** Only in system UI. On the receiving iPhone: a FIT TMR banner at the bottom of the App Switcher. On the receiving iPad: a FIT TMR icon in the Dock. FIT TMR adds no button and no setting.
- **What is offered.** Only the setup screen with a valid setup advertises Handoff. The advertised title is the mode and summary that the Presets sheet already shows, for example "EMOM · 1:00 × 10".
- **States.**
  - Setup valid: Handoff offered.
  - Setup not valid (orange error under the steppers): Handoff not offered.
  - Workout running, paused or finished: Handoff not offered.
  - Receiving app on setup: it switches to the mode, loads the setup and stays on setup. It never starts the timer. VoiceOver announces "Setup loaded."
  - Receiving app running or paused a workout: ignore the incoming setup. Never interrupt a workout.
  - Damaged or out-of-range data: ignore it silently and keep the current setup.
  - Handoff off, different Apple Account, devices apart: the system shows nothing. FIT TMR shows no message.
- **Copy.** One new string, for the VoiceOver announcement. Draft translations; a reviewer must check each one before it ships.

  | English | de | es | fr | it | ja | ko | pt-BR | ru | zh-Hans | zh-Hant |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | Setup loaded. | Einstellungen geladen. | Configuración cargada. | Réglages chargés. | Impostazioni caricate. | 設定を読み込みました。 | 설정을 불러왔습니다. | Ajustes carregados. | Настройки загружены. | 已载入设置。 | 已載入設定。 |

  The advertised title reuses the localized mode name and the existing summary format; it adds no new string.
- **Visual language.** No new UI. The loaded setup appears in the normal setup screen: near-black `#0B0B0C`, chalk `#F4F2EE`, orange `#FF6B1A` START, Barlow Condensed digits in the steppers.
- **Accessibility.** The announcement is polite and spoken once. Focus stays where it was. Nothing depends on colour.
- **iPhone, iPad and Apple Watch.** iPhone to iPad and iPad to iPhone. Apple Watch: not included. Apple's own watch apps (Timers, Stopwatch) hand off to iPhone, but a watch-to-phone handoff of a setup would cross the "no phone/watch sync" promise and needs its own product decision.
- **What not to do.**
  - Do not hand off a running, paused or finished workout.
  - Do not start the timer on the receiving device.
  - Do not add an in-app Handoff switch; the system setting controls it.
  - Do not send presets through Handoff; that is preset sync, a separate decision.
- **Human Interface Guidelines.** The HIG has no Handoff page (checked the Technologies and Patterns indexes on 2026-10-31). The nearest guidance is [Launching](https://developer.apple.com/design/human-interface-guidelines/launching): "Restore the previous state when your app restarts so people can continue where they left off."

## Background

### What this feature enables

- **Coach to class iPad.** Pia plans the class WOD on her iPhone on the bus: AMRAP 15:00. At the gym she unlocks her own iPad, taps the FIT TMR icon in the Dock, and the AMRAP 15:00 setup is ready.
- **Kitchen to garage.** Quinn sets Intervals 0:40 / 0:20 × 8 on his iPad while he reads the plan, then picks up his iPhone in the garage gym and continues from the App Switcher.
- **Not this.** Rosa starts an EMOM on her phone and wants the running clock on her iPad. Handoff does not do this; see [live session sync](live-session-sync.md) and [external display](external-display.md).

**How the Apple technology works.** *Handoff* lets a person start a task on one device and continue it on another nearby device. The app describes the current task as an `NSUserActivity`: a reverse-DNS type string, a human-readable title and a small `userInfo` payload. Apple's documentation says to "Add enough information to your user activity object to recreate the activity in your app at a later time." The app marks the activity current; the system advertises it to the person's other devices. On iPhone the person opens the App Switcher and taps the app banner; on iPad the Handoff icon appears in the Dock. The receiving app gets the activity and restores the task. Requirements: the same Apple Account in iCloud on both devices, Bluetooth and Wi-Fi on, Handoff on in Settings > General > AirPlay & Continuity, devices near each other. The app lists its activity types in `NSUserActivityTypes` in the Info.plist. SwiftUI offers `.userActivity(_:isActive:_:)` and `.onContinueUserActivity(_:perform:)`. No server and no entitlement are needed. `NSUserActivity` also has a typed payload API (`setTypedPayload(_:)` / `typedPayload(_:)`) and an error for a payload that is too large.

### How other apps do it

- **Apple Clock and Apple Watch Timers.** Apple's support page lists Clock among the apps that support Handoff. The Apple Watch User Guide lists Stopwatch and Timers among the watch apps that hand off to iPhone, and says "For Handoff to work, Apple Watch must be connected to your paired iPhone." What to copy: a timer app hands off what the person is looking at. What to note: Apple does not document what state Clock carries; we do not claim it.
- **Things (Cultured Code).** The Things 2.5 for iPad post (November 2014) says Handoff lets you "pull up the same project or area on another device with just a swipe," completing Handoff across Mac, iPhone and iPad. What works: Handoff carries the current view, not the whole database. What to copy: hand off only the setup on screen; data sync is a separate feature.
- **Kodeco "Handoff Tutorial: Getting Started" (archived).** A sample app (ShopSnap) advertises an activity with a type, a title and a small `userInfo` list, refreshes it when the OS asks, and restores it on the receiving device. It says Handoff does not work in the iOS simulator and needs two real devices on the same iCloud account. What to copy: the advertise, update and restore pattern. What to avoid: the UIKit app-delegate code; FIT TMR uses the SwiftUI modifiers.

**Lessons for FIT TMR**

- Hand off the screen, not the data store. For FIT TMR that is one `WorkoutConfiguration`.
- Make the receiving side safe: validate, never start the timer, never interrupt a workout.
- Plan a manual two-device test for every release.
- The value grows only if people often switch between their own iPhone and iPad mid-setup. We have no evidence that they do.

### Why we would do it

- Handoff needs no server, no account beyond the Apple Account and no entitlement.
- It reuses the existing `Codable`, validated `WorkoutConfiguration`.
- The same `NSUserActivity` can later feed Siri and Spotlight suggestions.

### Why we might not

- Low value: setup is two or three values, and presets already cover repeat workouts.
- It needs the same Apple Account, Bluetooth, Wi-Fi and Handoff on both devices; a shared gym iPad often fails the first condition (assumption).
- Low discoverability: a banner in the App Switcher or an icon in the Dock.
- It cannot be proved in a simulator.
- The privacy policy says the app does not copy values between devices; Handoff would send the setup through Apple's Continuity service, so the text must change.
- It must not carry a running session; people may expect it to.

### How it fits FIT TMR today

- `WorkoutConfiguration` (`FitnessTimer/Domain/WorkoutConfiguration.swift`) is `Codable` and validates on decode, so it fits a small payload.
- `WorkoutLibrary` (`FitnessTimer/Persistence/WorkoutLibrary.swift`) holds the selected mode and setups. `WorkoutSetupView.load(_:)` (`FitnessTimer/Features/WorkoutSetupView.swift`) already shows how to load a configuration of another mode: remember it, then select the mode.
- `WorkoutConfiguration.summary(locale:)` (an extension in `FitnessTimer/Domain/WorkoutDraft.swift`) builds the summary text a title could reuse; `PresetsView` already shows it with the mode name.
- `Configuration/FitnessTimer-Info.plist` has no `NSUserActivityTypes` key, and no code uses `NSUserActivity`.

## Technical plan

Not scheduled. When reopened:

### Changes to this repository

- `Configuration/FitnessTimer-Info.plist`: add `NSUserActivityTypes` with one type, `dev.aquilon.fitnesstimer.setup` (new).
- `FitnessTimer/Domain/SetupActivity.swift` (new): a pure encode/decode of a `WorkoutConfiguration` to and from a `userInfo` dictionary (or the typed payload API), compiled by SwiftPM.
- `FitnessTimer/Features/WorkoutSetupView.swift`: `.userActivity(_:isActive:_:)`, active only while the setup is valid; title from the mode name and summary.
- `FitnessTimer/Features/TimerRootView.swift` (or the app root): `.onContinueUserActivity(_:perform:)` that decodes the payload and loads it into setup only when the session is ready (not running, paused or finished).
- `FitnessTimer/Resources/Localizable.xcstrings`: "Setup loaded." in all 11 languages.
- `Marketing/AppStore/privacy-policy.md` and `README.md`: describe Handoff in the same change.

### Steps

1. RED: in a new `FitnessTimerTests/SetupActivityTests.swift`, a configuration written to the payload decodes to an equal value; a payload with `workSeconds: 0` for EMOM, or a missing key, decodes to `nil`. GREEN: implement `SetupActivity`.
2. RED: a `TimerSession` or library-level test that an incoming configuration is ignored while the session is running or paused. GREEN: implement the guard.
3. Wire the modifiers and the Info.plist key.
4. Commit after each green step.

### Verification

- Run `Scripts/verify.sh` and `swift test`.
- Two physical devices on the same Apple Account: set up EMOM on iPhone, continue on iPad, confirm the setup and that the timer did not start. Repeat in the other direction. Repeat with the iPad mid-workout and confirm nothing changes. The simulator cannot prove Handoff.

## Research

### Platform availability

- `NSUserActivity`: iOS and iPadOS 8+, watchOS 2+ (Apple documentation metadata).
- SwiftUI `.userActivity(_:isActive:_:)` and `.onContinueUserActivity(_:perform:)`: available on the app's minimum OS (26.0).
- Handoff needs the same Apple Account in iCloud, Bluetooth and Wi-Fi on, Handoff on, and devices near each other.

### Entitlements, capabilities and Info.plist keys

- `NSUserActivityTypes` array in `Configuration/FitnessTimer-Info.plist`. No entitlement.

### App Review and policy notes

- No guideline targets Handoff.
- The privacy policy must describe that a setup can be sent to the person's other devices.

### Open questions

- Should the watch also advertise its setup to the iPhone? `NSUserActivity` exists on watchOS, and Apple's Timers app does this. It would change the "no phone/watch sync" promise; product decision.
- Do coaches use their own iPad or a shared gym iPad? Unknown; this decides the value of the feature.

### Sources

Read on 2026-10-31:

- [NSUserActivity (Apple)](https://developer.apple.com/documentation/foundation/nsuseractivity)
- [Continue tasks across devices with Handoff (Apple Support)](https://support.apple.com/en-us/102426)
- [Use Handoff with Apple Watch (Apple Watch User Guide)](https://support.apple.com/guide/watch/apdc40081790/watchos)
- [Things 2.5 for iPad (Cultured Code blog)](https://culturedcode.com/things/blog/2014/11/things-2-5-for-ipad/)
- [Handoff Tutorial: Getting Started (Kodeco, archived)](https://www.kodeco.com/2240-handoff-tutorial-getting-started)
- [Launching, Human Interface Guidelines (Apple)](https://developer.apple.com/design/human-interface-guidelines/launching)
- [Technologies index, Human Interface Guidelines (Apple)](https://developer.apple.com/design/human-interface-guidelines/technologies)

Read for the earlier version of this document:

- [Handling user activity, Apple Developer Documentation (WatchKit)](https://developer.apple.com/documentation/watchkit/handling-user-activity)
