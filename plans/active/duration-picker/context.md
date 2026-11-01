# Context

## Study (2026-11-01)
Design and sources are in `docs/research/features/duration-picker.md`. Read for this task:
- Apple HIG Pickers (mirror text): wheels support keyboard entry; less granularity for minutes; countdown mode has no
  seconds.
- `UIDatePicker.minuteInterval`: the step must divide 60.
- mac-gallagher/DurationPicker README: minute/second mode, one step for each column, minimum and maximum duration.
- SAP Fiori DurationPicker: SwiftUI hour/minute/second columns.
- Calgary range slider and USWDS time picker: sliders for approximate values; fixed steps for pickers.
- Fitness timer App Store listings: the control is not shown, so not used as evidence.

## Decisions
- Wheels, not a slider: Intervals has 120 positions (~3 pt each on a phone track).
- 2026-11-01 owner feedback on build 79: the editor must be finer than the ± buttons, "1 or 5 seconds always in every
  mode". Chosen: a 00–59 seconds wheel in every mode, AMRAP included. The ± buttons keep `step(for:)` and move to the
  next step in their direction with `stepped(_:direction:for:)` (0:23 → 0:25 or 0:20).
- Out-of-range combinations snap with `clamped(_:for:)`, which keeps any second inside the limits; no error text.
- 2026-11-01 owner feedback on build 82: in Rest mode the wheel showed 0:13 while the app kept 0:15. Decision: every
  time field starts at 5 seconds, and the seconds wheel lists only `secondOptions(minute:for:)`, so it cannot show a
  value the draft would change. The watch Crown turns on `crownRange(for:)` to keep the ± grid (0, 15, 30 …).
- The watch keeps its Crown editor in ± steps; its ± buttons use `stepped`.
- "Seconds" already has reviewed translations; "Minutes" is new.
- The draft stores whole numbers and keeps every second of a stored value inside the limits (a 1.0 EMOM of 0:20
  stays 0:20).
- XCUITest can stop a 60-row wheel one row off under load; `setDuration` retries until the wheel reads the target.
- `ConfigurationError.outOfRange` stays: `WorkoutConfiguration` decoding throws it for bad stored data. Its message
  text and the other error messages are deleted; nothing shows them.

## Findings
- SwiftUI puts `accessibilityIdentifier` on the wheel `Picker`, not on its `PickerWheel` child. UI tests use
  `app.pickers[id].pickerWheels.firstMatch` (`XCUIApplication.wheel(_:)` in `DurationWheelTests.swift`).
- On simulator clones the UI-test runner failed to launch ("RequestDenied") during targeted runs with parallel testing;
  targeted runs use `-parallel-testing-enabled NO`. `Scripts/verify.sh` keeps its parallel workers.

## Evidence
- `swift test`: `WorkoutPresentationTests` (wheel options, clamping, two-digit labels) pass.
- iPhone 17 Pro simulator (iOS 26.5, the minimum): `DurationWheelTests` (3), `LaunchTests` (3), the four lifecycle
  classes and `PersistenceTests` (2) pass with the wheels.
- 2026-11-01 `SIMULATOR_ID=<Fitness Timer Phone Verification, iOS 27.2> Scripts/verify.sh` passed (iOS + watchOS,
  Debug + Release, all unit and UI tests), result `.build/Results/Verification-20261101T190332Z-EyUbAg`.
- An earlier run failed `RestLifecycleTests`: under parallel load XCUITest could not read the second wheel right after
  the minute wheel redrew it. `setDuration` now waits for the minute value and a hittable second wheel.

## Environment finding (not caused by this branch)
- On this Mac the only "iPhone 17 Pro" simulator runs iOS 26.5, so a plain `Scripts/verify.sh` picks it, and
  `HelpLinksTests` fails there on `main` too: the TV help section is iOS 27 only (`AppInformationView`), but the test
  expects it on every runtime. Set `SIMULATOR_ID` to an iOS 27.2 iPhone, or make the test follow `#available`.
