# Persistence: last configuration, named presets and session history

FIT TMR keeps every setting in memory today. This document proposes a shared, injected `WorkoutStore` that remembers the last configuration and the sound setting first, then named presets, then session history. The store lives in an App Group container, `group.dev.aquilon.fitnesstimer` (new), so that future App Intents, controls and widgets can read the same data from their own processes. Recommendation: **Do first**. Presets and history change the product promise in the README, so they are also a product decision.

## Implemented

Status: Phase A and Phase B complete on 2026-10-31 (branch `feature/persistence-presets`, merged into `main`). Phase C (history) is not started. Deviations from the plan below:

- Storage is `UserDefaults.standard` with Codable JSON values (`FitnessTimer/Persistence/WorkoutStore.swift`), not an App Group suite and not SwiftData. No extension reads shared data yet, and an App Group adds signing work for no current benefit. To share data later, pass `UserDefaults(suiteName:)` to `UserDefaultsWorkoutStore(defaults:)`, add the entitlement, and add reason `1C8F.1`.
- Presets are a Codable array in the same store (`WorkoutPresets`), not a SwiftData model. Decoding drops a damaged entry and keeps the others.
- Decoding of `WorkoutConfiguration` also checks the stepper ranges of `WorkoutField`, not only the throwing initializer.
- Each mode's configuration is saved whenever the setup is valid, not only on Start. `TimerSession` stores the sound and haptics settings; `WorkoutLibrary` stores the mode, the configurations and the presets.
- UI tests select an in-memory store with `-inMemoryWorkoutStore` instead of removing a persistent domain with `-resetWorkoutStore`.
- Apple Watch restores the open mode, each mode's setup and the sound setting. It has no preset screen and no sync.
- `PrivacyInfo.xcprivacy` declares only `CA92.1`.
- The presets button sits beside START in regular layouts, so the header fits one row on iPhone Air with the haptics button. Large text and very narrow windows keep it in the stacked header.
- The listing copy, privacy policy, support page and terms of use describe the stored values (`Marketing/AppStore/`).

## What

- Phase A: remember the last `WorkoutConfiguration` per `WorkoutMode` and the `isSoundEnabled` flag across launches. Use `UserDefaults(suiteName:)` for the App Group.
- Phase B: named presets. A preset is a name plus a `WorkoutConfiguration`. Use SwiftData with a `ModelConfiguration` that points at the App Group container.
- Phase C (later): session history. A record holds mode, configuration, `countedRounds` and the finish date. Use the same SwiftData container.
- Later option: CloudKit sync with `ModelConfiguration(cloudKitDatabase:)`. Out of scope here.
- The watch app shares the Domain code and the store protocol. It gets its own store instance in its own container. No phone/watch synchronization is implied.

## Why

- Users must re-enter the same times at every launch. The README states: "Settings and sessions are kept in memory and are lost when the process ends."
- App Intents, Control Center controls and widgets run outside the app process. Apple's WWDC24 session on controls states that a control's data "comes from a shared group container with your iOS app". A widget must create its own `ModelContainer` on the same store. A shared store is therefore the first step for every one of those features.
- `Configuration/Shared.xcconfig` sets `LM_SKIP_METADATA_EXTRACTION = YES` because no App Intents exist. Persistence must exist before intents arrive.
- `WorkoutConfiguration` already validates its inputs in a throwing initializer. Decoding can reuse that path, so stored data cannot bypass validation.

## Why not

- The App Group must be registered in the developer account for iOS and watchOS. Xcode Cloud signing cannot be verified locally.
- The app then needs a privacy manifest for the `UserDefaults` required-reason API.
- SwiftData adds schema versioning work for every later model change.
- Presets and history change the README product constraints ("no account, history, or saved presets"). This is a product decision.
- Stored defaults change UI tests that assume the built-in defaults at launch.

## How

### Changes to this repository

- `FitnessTimer.xcodeproj/project.pbxproj`: add App Groups capability to `FitnessTimer` and `FitnessTimerWatch` with `com.apple.security.application-groups: [group.dev.aquilon.fitnesstimer]`. Create checked-in `.entitlements` files under `Configuration/` and set each target’s `CODE_SIGN_ENTITLEMENTS` to its file.
- `FitnessTimer/Domain/WorkoutConfiguration.swift`: add `Codable`. Encode only `mode`, `workSeconds`, `restSeconds`, `rounds`. In `init(from:)`, decode those four values and call the existing throwing initializer. `WorkoutMode` is `String`-backed and needs no extra code.
- `FitnessTimer/Domain/WorkoutDraft.swift`: add `init(configuration:)` so a stored configuration fills the text fields.
- `FitnessTimer/Domain/WorkoutPreset.swift` (new): `struct WorkoutPreset: Identifiable, Codable, Equatable, Sendable` with `id`, `name`, `configuration`.
- `FitnessTimer/Services/WorkoutStore.swift` (new): `@MainActor protocol WorkoutStore` with `lastConfiguration(for:)`, `saveLastConfiguration(_:)`, `isSoundEnabled` get/set. Add `UserDefaultsWorkoutStore` with an injected `UserDefaults`.
- `FitnessTimer/Services/PresetStore.swift` (new): `@MainActor protocol PresetStore` with `presets()`, `save(_:)`, `delete(id:)`. Add `SwiftDataPresetStore` with a private `@Model` record class. Use `container.mainContext` only and return `WorkoutPreset` values, never `@Model` objects.
- `FitnessTimer/Timing/TimerSession.swift`: inject `store: any WorkoutStore`. Read `isSoundEnabled` in `init`. Write it in `didSet`. Call `store.saveLastConfiguration` in `start(_:)`.
- `FitnessTimer/Features/WorkoutView.swift` (line 15) and `FitnessTimerWatch/WatchTimerRootView.swift` (`WatchWorkoutView.init`): build the draft from `session.lastConfiguration(for: mode)`, not from `WorkoutDraft(mode:)`.
- `FitnessTimer/App/FitnessTimerApp.swift` and `FitnessTimerWatch/FitnessTimerWatchApp.swift`: create `UserDefaultsWorkoutStore(defaults: UserDefaults(suiteName: "group.dev.aquilon.fitnesstimer"))`. Add a launch argument `-resetWorkoutStore` that removes the persistent domain before the session exists. Pass it from `FitnessTimerUITests` and `FitnessTimerWatchUITests` so screenshots stay deterministic.
- `FitnessTimer/Resources/PrivacyInfo.xcprivacy` (new): `NSPrivacyTracking` false, empty `NSPrivacyCollectedDataTypes`, and one `NSPrivacyAccessedAPITypes` entry for `NSPrivacyAccessedAPICategoryUserDefaults` with reason `CA92.1`. Add `1C8F.1` when an extension reads the group suite. The Resources folder is already in both app targets, so one file covers iOS and watchOS.
- `README.md` (line 44) and `AGENTS.md` product constraints: state what is now persisted.
- `Package.swift`: confirm the new Services files compile on macOS for `swift test`. Unknown; check the target's `exclude` list.
- Tests: `FitnessTimerTests/WorkoutConfigurationTests.swift`, `FitnessTimerTests/WorkoutPresentationTests.swift`, `FitnessTimerTests/TimerSessionTests.swift`, plus `FitnessTimerTests/WorkoutStoreTests.swift` (new) and `FitnessTimerTests/PresetStoreTests.swift` (new).

### Steps

1. RED: in `WorkoutConfigurationTests`, assert that encode then decode returns an equal value, and that decoding `workSeconds: 0` for EMOM throws `ConfigurationError.invalidDuration`. GREEN: add the `Codable` conformance described above. REFACTOR: none.
2. RED: in `WorkoutStoreTests` (new), create `UserDefaults(suiteName: "test.\(UUID().uuidString)")`, save a configuration for `.intervals`, and read it back. Assert that corrupt data returns `nil`. Assert that `isSoundEnabled` round-trips. GREEN: implement `UserDefaultsWorkoutStore` with `JSONEncoder`/`JSONDecoder`. Remove the suite in a `defer`.
3. RED: in `TimerSessionTests`, add an in-memory `WorkoutStore` fake next to `RecordingCuePlayer`. Assert that `start(_:)` stores the configuration and that `isSoundEnabled = false` reaches the fake. GREEN: inject the store into `TimerSession`. Update `FrozenTimerClockTests` and the preview/watch constructors.
4. RED: in `WorkoutPresentationTests`, assert that `WorkoutDraft(configuration:)` produces the stored texts. GREEN: add the initializer. Wire `WorkoutView` and `WatchWorkoutView`.
5. RED: in `FitnessTimerUITests/LaunchTests.swift`, change a field, terminate, relaunch without `-resetWorkoutStore`, and assert the field shows the new value. GREEN: wire the app entry points and the launch argument. Add the argument to `StoreScreenshotTests`, `LayoutTests`, `PoseLayoutTests` and the watch UI tests.
6. Set the target entitlements paths in `FitnessTimer.xcodeproj/project.pbxproj` and the privacy manifest. Commit.
7. RED: in `PresetStoreTests` (new), use `ModelConfiguration(isStoredInMemoryOnly: true)`. Assert save, list sorted by name, and delete. GREEN: implement `SwiftDataPresetStore`. In production, use `ModelConfiguration(groupContainer: .identifier("group.dev.aquilon.fitnesstimer"))`.
8. Add preset UI only after the store is green. Keep history for a later plan.

### Verification

- Run `Scripts/verify.sh` and `swift test`.
- On the iPhone simulator: set EMOM to 45 seconds x 8, stop the app from the switcher, relaunch, and confirm 45 x 8. Mute, relaunch, and confirm muted.
- Run `Scripts/store_screenshots.sh` and confirm the PNGs in `Marketing/AppStore/` do not change.
- Inspect the built app with `codesign -d --entitlements - <app>` and confirm the App Group.
- Simulator builds disable signing, so a simulator run does not prove the App Group registration. Confirm the group in the developer account and run one Xcode Cloud archive.

## Research

### Platform availability

- `UserDefaults(suiteName:)`: iOS 7+, watchOS 2+. Pass the App Group identifier to share settings with extensions.
- `@AppStorage(_:store:)`: iOS 14+, watchOS 7+. It can read the same suite, but the store protocol keeps `TimerSession` testable.
- SwiftData `ModelConfiguration`: iOS 17+, watchOS 10+. The full initializer takes `groupContainer:` and `cloudKitDatabase:`. With an App Group entitlement and no explicit URL, SwiftData places the store in the group container root.
- iOS 26 SwiftData adds class inheritance and migration guidance (WWDC25 session 291). The preset model does not need inheritance.
- Minimum OS is 26.0, so no availability checks are needed.

### Entitlements, capabilities and Info.plist keys

- `com.apple.security.application-groups` with `group.dev.aquilon.fitnesstimer` on both app targets. Apple requires registration of app groups for iOS and watchOS apps.
- `PrivacyInfo.xcprivacy` with `NSPrivacyAccessedAPICategoryUserDefaults` and reason `CA92.1` ("read and write information that is only accessible to the app itself"). Use `1C8F.1` for App Group access by extensions. App Store Connect rejects uploads without declared reasons since May 1, 2024 (ITMS-91053).
- CloudKit later: iCloud capability and a container identifier. Not needed now.
- No Info.plist keys.

### App Review and policy notes

- Local storage of workout settings is not data collection. No consent prompt is needed.
- Guideline 5.1.1 applies only if history is later synced or shared.
- The required-reason declaration must match real use.

### Comparable implementations

- Apple, "Adopting SwiftData for a Core Data app": the app and a widget share one store in the App Group container root; the sample detects widget changes through SwiftData history. https://developer.apple.com/documentation/coredata/adopting-swiftdata-for-a-core-data-app
- Apple, "Backyard Birds": SwiftData models, App Intents interactive widgets and a watchOS target built on one data package. https://github.com/apple/sample-backyard-birds
- devbyjonni/Tabata: Swift 6, SwiftUI and SwiftData HIIT timer with automatic workout history. No formal license. https://github.com/devbyjonni/Tabata

### Open questions

- Should `TimerSession` own persistence, or should views write to the store? This document proposes the session, because `isSoundEnabled` lives there.
- Which model stores history, and how long is it kept? Product decision.
- Does the Xcode Cloud workflow in `docs/xcode-cloud.md` need changes for the new entitlement? Unknown; check the next cloud archive.

### Sources

- [Configuring app groups (Apple)](https://developer.apple.com/documentation/xcode/configuring-app-groups)
- [UserDefaults.init(suiteName:) (Apple)](https://developer.apple.com/documentation/foundation/userdefaults/init(suitename:))
- [ModelConfiguration (Apple)](https://developer.apple.com/documentation/swiftdata/modelconfiguration)
- [Describing use of required reason API (Apple)](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api)
- [NSPrivacyAccessedAPIType reason codes (Apple)](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitype)
- [WWDC24 10157: Extend your app's controls across the system (notes)](https://wwdcnotes.com/documentation/wwdc24-10157-extend-your-apps-controls-across-the-system/)
- [WWDC25 291: SwiftData inheritance and schema migration](https://developer.apple.com/videos/play/wwdc2025/291)
- [Apple Developer Forums: widgets need their own ModelContainer](https://developer.apple.com/forums/thread/756788)
- [Apple Developer Forums: adding an App Group to an existing SwiftData app](https://developer.apple.com/forums/thread/789173)
