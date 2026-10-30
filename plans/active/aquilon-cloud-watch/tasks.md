# Backlog

## Now

- [ ] Complete Xcode Cloud's initial Aquilon/GitHub onboarding and verify its first remote test/archive run.

## Next

- Record the cloud build URL/results and archive this task once remote validation passes.

## Later

- Hardware audio, wrist-down and Duo pose checks.
- Phone/watch session syncing if requested.

## Blocked

- Native Xcode UI startup fails and no browser is available. Initial Cloud onboarding must be completed through the user's Xcode session; no remote build is claimed yet.

## Done

- [x] Inspect signing/toolchains and current project; research three comparable source implementations and Apple guides.
- [x] Configure Aquilon IDs, versioning, automatic signing and committed shared schemes.
- [x] Add fail-fast Cloud post-clone generation, formatting/lint and portable/Python tests; verify on a fresh source checkout.
- [x] Add a watch companion sharing the tested engine, audible/haptic countdowns, native controls and 12 silent previews.
- [x] Verify watch UI tests fail against the scaffold before implementing modes and controls.
- [x] Fix audio hardware activation on MainActor using actor-owned session/player operations, with cancellation and initialization regression tests.
- [x] Test platform-aware simulator selection RED/GREEN.
- [x] Pass full iOS/watch Debug/Release builds, formatting/lint, 36 unit tests on each platform, six iOS UI tests and three watch UI tests.
- [x] Produce and verify an Aquilon-signed iOS archive with the embedded watch app after the user signed into Xcode.
- [x] Document exact Cloud test/archive actions, onboarding and remaining hardware/distribution checks.
- [x] Commit and push the verified implementation to origin/main (`1d11355`); request one-time Cloud onboarding and the first build link.
