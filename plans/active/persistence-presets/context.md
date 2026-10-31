# Context

## Studied implementations and sources

- docs/research/features/persistence-presets.md (read completely). Its three comparable implementations:
  Apple "Adopting SwiftData for a Core Data app", Apple "Backyard Birds", devbyjonni/Tabata. Those use
  SwiftData and an App Group; this change uses UserDefaults per the coordinator brief.
- cookpad/swift-user-defaults (https://github.com/cookpad/swift-user-defaults): Codable values stored as JSON
  `Data` per key; UI tests inject state through launch arguments. Same shape as `-inMemoryWorkoutStore`.
- omaralbeik/UserDefaultsStore (https://github.com/omaralbeik/UserDefaultsStore, archived): an
  `Identifiable` + `Codable` collection stored in a named UserDefaults store; the model for `WorkoutPresets`.
- Apple, "Describing use of required reason API": `NSPrivacyAccessedAPICategoryUserDefaults`, reason `CA92.1`
  for data that only the app reads.
  https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api
- Swipe-action accessibility: Apple Developer Forums thread 763499 and useyourloaf "SwiftUI Swipe Actions":
  give each swipe action a text label and expose the same actions through a visible menu or accessibility
  actions.

## Repository facts verified before coding

- `Package.swift` compiles only `Domain` and `Timing`; `Services` is excluded. New store code goes in a new
  `FitnessTimer/Persistence/` folder that SwiftPM and the watch target also compile.
- `FitnessTimerWatchTests` compiles `FitnessTimerTests/`, so unit tests must build on watchOS.
- `FitnessTimer/Resources` is a source of both app targets, so one privacy manifest file reaches both apps.
- `TimerRootView` recreates `WorkoutView` with `.id(selectedMode)`, which today resets the draft on every
  mode change.

## Evidence
- RED confirmed for: Codable configuration tests (compile failure), lossy preset decode (a duplicate entry
  consumed the next entry; fixed), store/library/session tests (compile failure), `PersistenceTests`
  (failed "EMOM is not equal to INTERVALS" with the store forced to in-memory), `PresetTests`
  (`presets.open` not found).
- `PrivacyInfo.xcprivacy` is present in Debug and Release `FitnessTimer.app`, `FitnessTimerWatch.app`, and in
  `FitnessTimer.app/Watch/FitnessTimerWatch.app`; `plutil -p` shows `CA92.1`, tracking false.
- Screenshots of the presets sheet (portrait, accessibility XXXL, landscape, duplicate name) were reviewed
  from the `PresetTests` result bundle.
- Not validated: Duo hardware or Duo simulator, physical devices. `LayoutTests` and `PoseLayoutTests` cover
  the setup header in generic rotations only.
- `Scripts/verify.sh` exit 0 on 2026-10-31 (SIMULATOR_ID iPhone 17, WATCH_SIMULATOR_ID Apple Watch SE 3 44mm):
  swift test 63 tests; iOS 65 Swift Testing tests and UI tests; watch 65 Swift Testing tests and 9 UI tests;
  no failures.
