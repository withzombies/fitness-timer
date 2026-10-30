# Aquilon distribution, Xcode Cloud and Apple Watch

## Contract

Use the user's Aquilon Security, LLC developer team and `dev.aquilon` bundle namespace. Configure `dev.aquilon.fitnesstimer`, automatic signing and release versioning in XcodeGen. Add Xcode Cloud post-clone generation/quality checks and shared discoverable iOS/watch schemes. Document concrete cloud test/archive actions and complete remote onboarding when repository access permits.

Add an independent-running companion watchOS 26+ app, embedded in the iOS app, using the existing deterministic timer engine/session. Support the four workout modes, configuration, initial and boundary 3/2/1 beeps, pause/resume/reset, mute, and AMRAP rounds with a compact accessible SwiftUI interface and previews. Share source files directly; do not add a new runtime framework. Foreground timing/audio policy remains unchanged; watch screen sleep follows the system.

No phone/watch session syncing, HealthKit/workout recording, background runtime guarantees, public App Store submission, or TestFlight distribution is included. Repository access and Xcode Cloud/App Store Connect authorization are external prerequisites; never report local scripts as a successful cloud run.

## Approach

Use the existing domain/timing files on both platforms, a watch-specific presentation and haptic/screen adapter, and the existing AVAudioPlayer service for audible cues. Add a watch scheme containing the existing portable tests and watch UI regression tests. Keep generated project contents ignored except shared schemes required for discovery, regenerate during post-clone, and gate formatting/lint and portable tests there. Native test/archive actions belong to Xcode Cloud workflows.

Alternatives: a watch-only separate product would complicate distribution; a synchronized remote-control watch adds connectivity/state ownership beyond this request. Both are deferred.

## Acceptance

- All app/test identifiers use dev.aquilon; all targets inherit the verified Aquilon team, strict concurrency and warnings-as-errors.
- Generated iOS and watch schemes are discoverable and reproducible from a clean checkout; post-clone script propagates failures.
- Existing iOS Debug/Release and all unit/UI tests pass.
- Watch Debug/Release builds, shared unit tests and new watch UI tests pass on an available runtime; unavailable runtime/device checks are explicit.
- Document first cloud workflow setup and separate iOS/watch test actions plus signed archive. State exactly whether a cloud run was started.
- All new behavior follows RED/GREEN, zero lint/format warnings, and compiling commits.
