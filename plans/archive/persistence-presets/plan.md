# Persistence and named presets

Status: complete on 2026-10-31. Merged into `main`. Follow-ups are in `tasks.md`.

## Goal

Keep the selected mode, the last valid configuration of each mode and the sound setting across launches on
iPhone, iPad and Apple Watch. Let iPhone/iPad users save, start, load, rename and delete named presets.
Never persist a running session.

## Approach

1. Domain: `WorkoutMode` and `WorkoutConfiguration` become `Codable`. Decoding checks the setup ranges of
   `WorkoutField` and then calls the throwing initializer. `WorkoutDraft(configuration:)` fills the fields.
   `WorkoutPreset` and the `WorkoutPresets` collection validate names (trimmed, 1...30 characters, unique
   without regard to case) and decode leniently (a bad entry is dropped, not the list).
2. Persistence (`FitnessTimer/Persistence/`, compiled by SwiftPM, iOS and watchOS): a `@MainActor`
   `WorkoutStore` protocol reads and writes JSON `Data` by key. `UserDefaultsWorkoutStore(defaults: .standard)`
   is the production store; an App Group suite can replace `.standard` later. `InMemoryWorkoutStore` is
   selected by the `-inMemoryWorkoutStore` launch argument for UI and screenshot tests. A protocol extension
   holds the typed accessors and the fallback to `WorkoutConfiguration.defaults(for:)`.
3. `TimerSession` reads and writes the sound setting through the store. `WorkoutLibrary` (`@Observable`,
   `@MainActor`) owns the selected mode, the per-mode configurations and the presets.
4. iPhone/iPad UI: a presets button in the setup header opens a sheet with native navigation: save the current
   setup, list presets, tap a row to load it, a Start button per row, swipe and a menu for rename and delete.
5. Watch: restores the last opened mode and each mode's configuration. No preset UI, no sync.
6. `PrivacyInfo.xcprivacy` in `FitnessTimer/Resources/` (built into both apps) declares UserDefaults `CA92.1`.

## Decisions (from the coordinator brief)

- `UserDefaults.standard` and Codable JSON instead of the App Group and SwiftData proposed in
  `docs/research/features/persistence-presets.md`: no extension reads shared data yet.
- Configurations are saved whenever the setup is valid, not only on Start, so switching modes keeps values.
