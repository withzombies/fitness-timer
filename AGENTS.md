# Fitness Timer development guidelines

## Working agreement

- Prefer testability, consistency, simplicity, and reversibility, in that order.
- Before coding a feature, study three comparable implementations using an internet search and at least three credible primary sources. Read the relevant public guides or source files completely and record what was studied in the task context. Do not claim to have reviewed unavailable proprietary source code.
- Use RED–GREEN–REFACTOR: add a focused failing test, run it and confirm the expected failure, implement the minimum behavior, then refactor while green. Bootstrap configuration and generated files do not need artificial tests.
- Fix failing tests; never skip, disable, or weaken them to make a build pass.
- Delete dead code. Backward compatibility and deprecation scaffolding are not required.
- Make small commits explaining why. Every commit must compile, pass all existing tests, and have zero compiler or linter warnings. New behavior requires tests.
- Keep substantial work in `plans/active/<task>/plan.md`, `context.md`, and `tasks.md`; update evidence and remaining work as you go.
- When every task in a plan is done, move the plan to `plans/archive/<task>/` with `git mv`. First copy any open item to an active plan, then fix links to the old path.

## Architecture

- `FitnessTimer.xcodeproj/project.pbxproj` is authoritative. Edit the native project directly in Xcode 27.2; open `FitnessTimer.xcodeproj` after checkout. Shared build policy and checked-in app Info.plists live in `Configuration/`.
- Commit shared schemes and the checked-in `TestPlans/` inputs. Source folders are filesystem-synchronized; review phone/watch membership exceptions when adding shared sources. Configuration files must remain outside target resources.
- The `FitnessTimerWidgets` extension (`dev.aquilon.fitnesstimer.widgets`) draws the iPhone Live Activity. It compiles only the `FitnessTimer/` files listed in its exception set, plus the catalog and the Barlow fonts with their licenses; ActivityKit files are watch membership exceptions. A running iPhone workout keeps going in the background: `WorkoutKeepAlive` runs an HealthKit workout session with no workout builder, so nothing is collected or saved to Health (trainers use the app), while the cue player holds the audio session with silence between the audible cues. Never add a workout builder or save a workout without a product decision. iOS refuses Live Activity updates from an app that is only playing background media, which is why audio alone is not enough. Health access is asked once on a launch sheet (`BackgroundAccessPrompt`); UI tests skip it with `-skipBackgroundAccessPrompt`. If access is declined, cues still play and the card keeps only what the system clocks can show. App Review notes must explain guidelines 2.5.1 (workout session) and 2.5.4 (audio mode).
- Distribution uses Aquilon Security, LLC (`ZHKQWG3G6W`), `dev.aquilon.fitnesstimer`, its `.watchkitapp` companion and the `.widgets` extension. Keep versions and signing consistent across embedded targets.
- Use Swift 6 language mode and complete strict concurrency in every target and configuration. Do not use `@unchecked Sendable`, `nonisolated(unsafe)`, or concurrency-warning suppressions to bypass correctness.
- Native targets enable approachable concurrency and member import visibility. App defaults are `MainActor`; tests default to `nonisolated`. Domain/timer values and cross-actor audio interfaces are explicitly `nonisolated` and `Sendable`. UI/session state and platform adapters remain explicitly `@MainActor`. The portable tools-6.2 harness uses nonisolated defaults and Swift 6 language mode.
- Derive time from an injected monotonic clock; never decrement a counter on each callback. Unit tests advance fake time without waiting.
- Keep audio and screen-awake side effects behind small injected interfaces. Test production behavior, not the existence of test doubles.
- Audio-session activation/deactivation must not block MainActor. Queue and cancel playback in order; release the session even if a pending activation finishes after reset.
- Use native SwiftUI navigation, safe areas, size classes, and available layout space. Never infer layout from device names, fixed screen bounds, or orientation alone.
- Preserve active sessions through resizing, navigation, and display transitions. Support accessibility text, VoiceOver, and controls that remain reachable in narrow windows.

## Toolchain and verification

The current baseline is installed Xcode 27.2 RC (27B48) / Swift 6.4.2, SwiftLint 0.64.1, and SwiftFormat 0.64.0; minimum iOS/iPadOS is 26.0. Swift's language-mode build setting is `6.0`, not the compiler's patch version.

```sh
swiftformat --lint .
swiftlint lint --strict
Scripts/verify.sh
```

`Scripts/verify.sh` checks formatting/lint, builds Debug and Release, and runs all iOS/watchOS unit/UI tests. Set `SIMULATOR_NAME` and `WATCH_SIMULATOR_NAME`, or their corresponding `SIMULATOR_ID` / `WATCH_SIMULATOR_ID`, to choose destinations. Both runtimes are required; never skip an unavailable test platform. Simulator checks disable signing.

Follow the supplied HTML and PNG design references for presentation. Keep Barlow font license notices with bundled assets; the extra weights under `Design/Fonts/` are design-time only and never ship. App icons are rendered from `Design/Icons/*.svg` by `python3 Scripts/store_assets.py icons`, and App Store screenshots by `Scripts/store_screenshots.sh` into `Marketing/AppStore/`; both need headless Google Chrome and ImageMagick in addition to Xcode. Never hand-edit the generated PNGs. The cue WAVs in `FitnessTimer/Resources/Sounds/` come from `python3 Scripts/generate_sounds.py` (its `main`); `Scripts/tests/test_generate_sounds.py` fails when the committed files differ from its output, so change the tones there and never hand-edit the WAVs. SwiftUI previews live in `FitnessTimer/Features/TimerPreviews.swift`; the shared DEBUG-only `PreviewClock` and `SilentPreviewServices` in `FitnessTimer/Features/PreviewSupport.swift` must never play audio or change idle-timer state. Stored settings go through the injected `WorkoutStore`; UI and screenshot tests launch with `XCUIApplication.withCleanStore()` (`-inMemoryWorkoutStore`) unless they test a relaunch, and previews use `InMemoryWorkoutStore`. `withCleanStore()` also runs the timer ten times faster (`-uiTestClockScale`); pass `fastClock: false` only when a test checks the real lead-in. Every UI test launch goes through `XCUIApplication.localized()`, which also passes `-muteCueAudio` (cues at volume 0, so test runs are silent) and `-skipBackgroundAccessPrompt`. UI test classes run in parallel on simulator clones: keep each test independent, and give a slow test its own class. Verification tests do not save screenshots; App Store screenshots are made on demand. Active fold regions use the system ArrangementView on iOS 27.1+, outside scrolling containers; ordinary windows retain the size-driven layout.

New user-visible strings, including accessibility labels, values and hints, go through `FitnessTimer/Resources/Localizable.xcstrings` with a reviewed translation for every language in the project's `knownRegions` (and each language's CLDR plural forms for counts); use plural variants for counts and `LocalizedStringResource` in domain code. `Scripts/tests/test_source_strings.py` fails when a user-facing literal in either app has no catalog key; text built from plain `String` values is not scanned, so keep display text in `LocalizedStringResource` or `LocalizedStringKey`. Format durations and counts with Foundation styles and an explicit locale in tests. UI tests find elements by accessibility identifier and pin the language with `XCUIApplication.withCleanStore(language:locale:)`.

The watch app reuses domain/timing/theme/audio sources and owns an independent local session. Watch previews live in `FitnessTimerWatch/WatchPreviews.swift`. Keep the foreground-only policy explicit: no HealthKit session or extended runtime is requested, and watchOS controls display sleep. Do not imply phone/watch synchronization.

Xcode Cloud bootstraps with `ci_scripts/ci_post_clone.sh`; configure native Test and Archive actions using the shared schemes as described in `docs/xcode-cloud.md`. Local distribution is documented in `docs/local-distribution.md` and implemented by `Scripts/distribute.py`; uploads retain verification/artifact evidence and must not select unrelated builds. A local bootstrap/build does not prove a cloud run. Remote access and first-time App Store Connect onboarding must be verified separately.

Full-screen iPhone Duo validation requires Xcode 27.1+ and the matching simulator. Do not call generic resizing tests Duo-device validation. Physical-device audio, auto-lock, and unavailable device checks must be reported honestly.

## Handoffs

Give implementers concise, specific instructions grounded in inspected files. Identify proposed paths as new when they do not exist. State missing information rather than inventing repository facts. Keep user-facing explanations focused on behavior, verification, and material limitations.
