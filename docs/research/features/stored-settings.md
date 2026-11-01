# Stored settings

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Done 2026-10-31 | Do | iPhone, iPad, Apple Watch | — | — | None |

## Executive summary

FIT TMR now remembers how you left it. When you open the app, it shows the timer mode you used last, the times and rounds you set for each mode, and your sound and haptics choices. You do not type "EMOM 45 seconds × 8" again every day.

Before this feature, the app forgot everything when it closed. A lifter who rests 2:30 between heavy sets, or an athlete who always does the same EMOM, had to set it again at every launch. Muted sound came back on. This affected every person, every day, on iPhone, iPad and Apple Watch.

The feature shipped on 2026-10-31. Each device keeps its own values; nothing is copied between devices and nothing leaves the device. A workout that is running or paused is never stored: a relaunch always opens the setup screen. The same storage also holds [presets](presets.md), and it is the base for later features such as [session history](session-history.md), [widgets](widgets.md) and [controls](controls.md).

The open decision is when to move the values into a shared container. Widgets, controls and Siri run outside the app, and they cannot read the values until we make that move. The move is small, but it changes signing for both apps and we can prove it only in a signed cloud build.

The largest risk is silent damage: a stored value that no longer fits the setup rules. The app ignores any damaged or out-of-range value and uses the built-in default, so the worst case is a reset setup, never a crash or an impossible workout.

## Design guidance

Stored settings have no screen of their own. The design rule is: the app opens exactly as the athlete left the setup.

- **Where it appears.** The setup screen on iPhone, iPad and Apple Watch. The mode picker selects the last mode. Each stepper shows the last valid value for that mode. The sound and haptics buttons show their last state.
- **States.**
  - First launch or empty store: built-in defaults (EMOM 1:00 × 10, AMRAP 10:00, Rest 1:30, Intervals 0:30 / 0:30 × 5). Sound on, haptics on.
  - Saved: the last valid setup of each mode. A value is saved as soon as the setup is valid, not only when the athlete taps START, so switching modes keeps each mode's values.
  - Editing an invalid value: the app keeps the last valid value in storage. The orange error line under the steppers stays the only message.
  - Damaged or out-of-range stored value: the app uses the default without a message. Do not show an error for this; the athlete cannot fix it.
  - Running or paused workout: never stored. After a relaunch the setup screen shows the setup that was used.
- **Copy.** No new text. The feature must not add a "Restore" or "Remember settings" control. HIG: "Minimize the number of settings you offer."
- **Visual language.** No change: near-black background `#0B0B0C`, chalk text `#F4F2EE`, orange `#FF6B1A` for work and START, blue `#4DA3FF` for rest, Barlow for text, Barlow Condensed for digits.
- **Accessibility.** VoiceOver reads the restored values in the same way as typed values. A restore must not move focus or announce anything.
- **iPhone, iPad and Apple Watch.** iPhone and iPad restore the selected mode, each mode's setup, sound and haptics. Apple Watch restores the mode that was open, each mode's setup, sound and haptics. Each device keeps its own values.
- **What not to do.**
  - Do not restore a running or paused workout. A relaunch in the middle of a set is not a safe place to start a clock.
  - Do not add an "erase settings" screen. Deleting the app removes all values (privacy policy).
  - Do not imply that the phone and the watch share settings.
- **Human Interface Guidelines.** [Launching](https://developer.apple.com/design/human-interface-guidelines/launching): "Restore the previous state when your app restarts so people can continue where they left off." [Settings](https://developer.apple.com/design/human-interface-guidelines/settings): good defaults, few settings, task options in the task screen.

## Background

### What this feature enables

- **Daily lifter.** Ana rests 2:30 between squat sets. She opens FIT TMR on her iPhone between sets on Monday, Wednesday and Friday. Rest mode with 2:30 is already set. She taps START.
- **CrossFit class.** Ben does the same EMOM warm-up, 45 seconds × 8, before every class. He opens the watch app at the box and starts it with no setup.
- **Shared gym.** Chloe mutes sound because the gym plays loud music and she wears headphones. Muted stays muted the next day; haptics stay on.

**How the Apple technology works.** `UserDefaults` is a small key-value store that the system keeps on disk for each app. The app writes a value under a key; the value is still there after the app ends. It suits small settings, not large data. An *App Group* is a shared container that an app and its extensions (widgets, controls, intents) can all read. It needs an entitlement and registration in the developer account. Apple lists `UserDefaults` as a *required-reason API*: the app's privacy manifest must declare why the app uses it. Reason `CA92.1` covers data that only the app itself reads; reason `1C8F.1` covers data in an App Group. App Store Connect rejects uploads without the declaration. SwiftData is Apple's larger object database; it was planned but not used.

### How other apps do it

- **Seconds Pro Interval Timer (Runloop).** The App Store listing says "Seconds Pro runs on the watch by itself, so the phone can stay in the locker," and that the watch "fetches whatever it is missing from iPhone each time the watch app opens." What works: the watch is useful with no phone. What to avoid for FIT TMR now: copying data between devices, which changes our "no phone/watch sync" promise (see [preset sync](preset-sync.md)).
- **cookpad/swift-user-defaults (open source).** Stores `Codable` values in `UserDefaults` as JSON or property lists, and lets UI tests inject values through launch arguments. The README warns that large models do not belong in `UserDefaults`. What to copy: JSON values per key and a launch argument for tests. FIT TMR uses the same shape with `-inMemoryWorkoutStore`.
- **omaralbeik/UserDefaultsStore (open source, archived 2022).** Stores a collection of `Identifiable` and `Codable` objects in a named `UserDefaults` store, with save, fetch by id and delete. What to copy: a small typed collection on top of `UserDefaults`. What to avoid: an archived dependency; FIT TMR writes the few lines itself.
- **Apple sample "Adopting SwiftData for a Core Data app".** The app and its widget share one store in the App Group container. With the App Group entitlement, SwiftData puts the store in the group container root, and copies an existing store there when an app adds a group later. The sample lists a shared `UserDefaults(suiteName:)` key as one way for a widget to signal a change. What to copy later: one shared container for the app and its extensions.

**Lessons for FIT TMR**

- Keep stored data small and typed. JSON in `UserDefaults` is enough for settings and a short preset list.
- Keep the store behind one injected interface so tests and previews use an in-memory store.
- Add the App Group only when the first extension needs the data.
- Validate on read. Never let stored data create a workout that the setup screen would reject.

### Why we would do it

- People repeat the same setup. Re-entry at every launch was the most common friction.
- Muted sound or haptics must stay muted in a shared gym.
- [App Intents](app-intents-siri.md), [controls](controls.md) and [widgets](widgets.md) run outside the app process and need stored data. Apple's WWDC24 session on controls says a control's data "comes from a shared group container with your iOS app".
- `WorkoutConfiguration` already validates its inputs in a throwing initializer. Decoding reuses that path, so stored data cannot bypass validation.

### Why we might not

- Stored defaults change UI tests that assume the built-in defaults at launch. (Solved with the in-memory store.)
- The app needs a privacy manifest for the `UserDefaults` required-reason API. (Done.)
- A later App Group must be registered in the developer account for iOS and watchOS. Xcode Cloud signing cannot be verified locally.

### How it fits FIT TMR today

- `FitnessTimer/Persistence/WorkoutStore.swift` defines `WorkoutStoreKey`, the `WorkoutStore` protocol, `UserDefaultsWorkoutStore` (on `UserDefaults.standard`), `InMemoryWorkoutStore` and `makeWorkoutStore(arguments:)`.
- `FitnessTimer/Persistence/WorkoutLibrary.swift` keeps the selected mode, each mode's configuration and the presets.
- `TimerSession` (`FitnessTimer/Timing/TimerSession.swift`) stores the sound and haptics settings through the store.
- `FitnessTimer/App/FitnessTimerApp.swift` and `FitnessTimerWatch/FitnessTimerWatchApp.swift` create the store and the library.
- `FitnessTimer/Resources/PrivacyInfo.xcprivacy` declares `CA92.1`. The Resources folder is in both app targets, so one file covers iOS and watchOS.
- UI tests use `-inMemoryWorkoutStore` through `XCUIApplication.withCleanStore()`. `PersistenceTests` (`FitnessTimerUITests/PersistenceTests.swift`) and `WatchPersistenceTests` (`FitnessTimerWatchUITests/WatchWorkoutTests.swift`) check a real relaunch. `FitnessTimerTests/WorkoutStoreTests.swift` covers the store.
- `Package.swift` compiles `Domain`, `Persistence` and `Timing` for `swift test` on macOS.
- No App Group exists yet. `Configuration/Shared.xcconfig` sets `LM_SKIP_METADATA_EXTRACTION = YES` because no App Intents exist.

## Technical plan

### What was built

Built on branch `feature/persistence-presets` and merged into `main` on 2026-10-31 (archived plan: `plans/archive/persistence-presets/`). Differences from the earlier plan:

- Storage is `UserDefaults.standard` with Codable JSON values, not an App Group suite and not SwiftData. No extension reads shared data yet, and an App Group adds signing work for no current benefit.
- `WorkoutConfiguration` and `WorkoutMode` are `Codable`. Decoding checks the stepper ranges of `WorkoutField` and then calls the throwing initializer.
- `WorkoutDraft(configuration:)` fills the setup fields from a stored configuration.
- Each mode's configuration is saved whenever the setup is valid, not only on Start.
- `TimerSession` stores sound and haptics; `WorkoutLibrary` stores the mode, the configurations and the presets.
- UI tests select an in-memory store with `-inMemoryWorkoutStore` instead of removing a persistent domain with `-resetWorkoutStore`.
- Apple Watch restores the open mode, each mode's setup, sound and haptics. It has no preset screen and no sync.
- `PrivacyInfo.xcprivacy` declares only `CA92.1`. `plutil -p` showed it in the Debug and Release iPhone app, the watch app and the embedded watch app.
- The listing copy, privacy policy, support page and terms of use describe the stored values (`Marketing/AppStore/`).

### Follow-up: App Group (when the first extension needs data)

1. `FitnessTimer.xcodeproj/project.pbxproj`: add the App Groups capability to `FitnessTimer` and `FitnessTimerWatch` with `com.apple.security.application-groups: [group.dev.aquilon.fitnesstimer]`. Add checked-in `.entitlements` files under `Configuration/` (new) and set each target's `CODE_SIGN_ENTITLEMENTS`.
2. RED: in `FitnessTimerTests/WorkoutStoreTests.swift`, write values through a `UserDefaultsWorkoutStore` on a test suite and read them through a second store on the same suite. GREEN: pass `UserDefaults(suiteName: "group.dev.aquilon.fitnesstimer")` to `UserDefaultsWorkoutStore(defaults:)` in the app entry points. Copy existing values from `.standard` once, so people keep their setups.
3. `FitnessTimer/Resources/PrivacyInfo.xcprivacy`: add reason `1C8F.1`.
4. Update `README.md`, `AGENTS.md` and `Marketing/AppStore/privacy-policy.md` in the same change.

### Verification

- Done: `Scripts/verify.sh` exit 0 on 2026-10-31 (iPhone 17 and Apple Watch SE 3 44mm simulators); `swift test` passed.
- Manual check: set EMOM to 45 seconds × 8, stop the app from the switcher, relaunch, and confirm 45 × 8. Mute, relaunch, and confirm muted.
- Run `Scripts/store_screenshots.sh` and confirm that the PNGs in `Marketing/AppStore/` do not change.
- Not verified: physical devices; Duo hardware.
- When the App Group is added: inspect the built app with `codesign -d --entitlements - <app>`. Simulator builds disable signing, so a simulator run does not prove the App Group. Confirm the group in the developer account and run one Xcode Cloud archive.

## Research

### Platform availability

- `UserDefaults(suiteName:)`: iOS 7+, watchOS 2+. Pass the App Group identifier to share settings with extensions.
- `@AppStorage(_:store:)`: iOS 14+, watchOS 7+. It can read the same suite, but the store protocol keeps `TimerSession` testable.
- Minimum OS is 26.0, so no availability checks are needed.

### Entitlements, capabilities and Info.plist keys

- Now: none. `PrivacyInfo.xcprivacy` with `NSPrivacyAccessedAPICategoryUserDefaults` and reason `CA92.1` ("read and write information that is only accessible to the app itself").
- Later: `com.apple.security.application-groups` with `group.dev.aquilon.fitnesstimer` on both app targets, and reason `1C8F.1`. Apple requires registration of App Groups for iOS and watchOS apps.
- App Store Connect rejects uploads without declared reasons since May 1, 2024 (ITMS-91053).

### App Review and policy notes

- Local storage of workout settings is not data collection. No consent prompt is needed.
- The required-reason declaration must match real use.

### Open questions

- Does the Xcode Cloud workflow in `docs/xcode-cloud.md` need changes for the App Group entitlement? Unknown; check the first cloud archive after the group is added.
- Should the App Group move happen with the first widget or control, or earlier? Recommendation: with the first extension.

### Sources

Read on 2026-10-31:

- [Launching, Human Interface Guidelines (Apple)](https://developer.apple.com/design/human-interface-guidelines/launching)
- [Settings, Human Interface Guidelines (Apple)](https://developer.apple.com/design/human-interface-guidelines/settings)
- [Adopting SwiftData for a Core Data app (Apple sample)](https://developer.apple.com/documentation/coredata/adopting-swiftdata-for-a-core-data-app)
- [Seconds Pro Interval Timer, App Store listing](https://apps.apple.com/us/app/seconds-pro-interval-timer/id363978811)
- [cookpad/swift-user-defaults (GitHub)](https://github.com/cookpad/swift-user-defaults)
- [omaralbeik/UserDefaultsStore (GitHub)](https://github.com/omaralbeik/UserDefaultsStore)

Read for the earlier version of this document:

- [Configuring app groups (Apple)](https://developer.apple.com/documentation/xcode/configuring-app-groups)
- [UserDefaults.init(suiteName:) (Apple)](https://developer.apple.com/documentation/foundation/userdefaults/init(suitename:))
- [Describing use of required reason API (Apple)](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api)
- [NSPrivacyAccessedAPIType reason codes (Apple)](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitype)
- [WWDC24 10157: Extend your app's controls across the system (notes)](https://wwdcnotes.com/documentation/wwdc24-10157-extend-your-apps-controls-across-the-system/)
- [Apple Developer Forums: widgets need their own ModelContainer](https://developer.apple.com/forums/thread/756788)
