# November 20 App Review remediation

Address submission 448b8e79-62cd-483d-92e9-e7e942e2c38a, version 1.0.0 (123).

## Acceptance

- Watch icon has an opaque light chalk background, dark lettering and an orange progress accent, with existing circular-safe geometry.
- Generated PNG comes from the SVG through `python3 Scripts/store_assets.py icons`.
- Regression test fails on the old rendered background and passes on the corrected one.
- Review reply clearly distinguishes Live Activities from gallery widgets and provides verified reproduction steps.
- Existing untracked review reply and external TestFlight task remain untouched.
- Formatting, strict lint, Python/portable tests, Debug/Release builds and native iOS/watchOS tests pass before committing.

## Scope

Change Watch SVG/PNG, asset regression test, and a new dated review reply. No new widgets, app behavior changes, uploads or messages to Apple. Verify available simulators; report physical-device and exact-review-device limitations honestly.
