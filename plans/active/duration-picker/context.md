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
- Seconds column uses `WorkoutField.step(for:)`; AMRAP (step 60) has no seconds column.
- Out-of-range combinations snap with `clamped(_:for:)`; no error text.
- The watch keeps its Crown editor; it adopts the shared `clamped`.
- "Seconds" already has reviewed translations; "Minutes" is new.
- The draft stores whole numbers and snaps stored values onto the step. Version 1.0 accepted typed seconds, so a
  stored EMOM of 0:20 now loads as 0:15 (no backward compatibility, per AGENTS.md).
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
