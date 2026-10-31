# Aquilon signing and Xcode Cloud

## Project identity

| Setting | Value |
| --- | --- |
| Developer team | Aquilon Security, LLC — `ZHKQWG3G6W` |
| iPhone/iPad app | `dev.aquilon.fitnesstimer` |
| Embedded watch companion | `dev.aquilon.fitnesstimer.watchkitapp` |
| Version / initial build | `1.0.0` / `1` |
| Signing | Automatic, inherited by every target |

These are configured in `project.yml`; regenerate rather than changing signing in the generated project. Xcode Cloud manages its build numbers. Both app targets inherit the same version and build settings. The app uses no encryption beyond the OS and declares no non-exempt encryption.

## Repository support

`ci_scripts/ci_post_clone.sh` installs missing XcodeGen/SwiftFormat/SwiftLint tools, logs their versions, regenerates the project, checks formatting and strict lint, runs simulator-selection tests, and runs the portable Swift tests. It stops on the first failure. Native iOS/watch unit and UI tests run through the workflow's Test actions, not through nested `xcodebuild` calls in a hook.

Generated shared schemes are committed for discovery. The project file and generated Info.plists remain ignored and are recreated after checkout. `FitnessTimer` tests the iOS app; `FitnessTimerWatch` tests the independent-running companion using the same domain/session test files. Both schemes archive Release builds. The iOS archive embeds the watch app for distribution together.

The tested local tools are XcodeGen 2.46.0, SwiftFormat 0.64.0 and SwiftLint 0.64.1. Homebrew supplies missing cloud tools; their versions appear in each hook log. If tool updates change formatting or generation, update the tools/source together and re-run all gates. Select an Xcode version with the iOS 27.1+ SDK for ArrangementView; prefer Xcode 27.2 to match local verification. The deployment minimum remains iOS/watchOS 26.0.

## Workflow operation

Cloud access is active for [withzombies/fitness-timer](https://github.com/withzombies/fitness-timer). The Account Holder accepted the updated agreement. The iOS product's Default workflow now contains required Test actions for FitnessTimer (recommended iPhones and iPads) and FitnessTimerWatch (recommended Apple Watches), using scheme settings. Default also archives FitnessTimer with Distribution Preparation set to None and no distribution post-action. It runs for main changes and pull requests targeting main. A build-only run does not prove either Test action passed. The watch product’s separate Default workflow also requires a watchOS Test action using `FitnessTimerWatch` and recommended Apple Watches; it must not duplicate the iOS scheme.

1. Push validated commits, including generated shared schemes and the post-clone hook.
2. Start Default on the intended branch for required iOS/iPad/watch tests.
3. Inspect Default’s Archive action for the signed iOS archive containing the watch companion. This workflow has no distribution post-action.
4. Inspect results for both Test actions and Archive; retain the commit SHA and build links. Do not infer test success from a build-only action.

## Workflow configuration

Use `main` changes and pull requests targeting `main` as start conditions. Choose a supported Xcode 27.1+ image and matching simulator runtimes from the cloud UI.

| Action | Scheme | Configuration | Destination / purpose |
| --- | --- | --- | --- |
| Test | `FitnessTimer` | Debug | Available iPhone and iPad simulators; all iOS unit/UI tests |
| Test | `FitnessTimerWatch` | Debug | Available Apple Watch simulator; shared unit and watch UI tests |
| Archive | `FitnessTimer` | Release | iOS generic device; signed iPhone/iPad app with embedded watch app |

If the UI offers one platform/scheme per workflow, create an additional watch Test workflow with the same start conditions and `FitnessTimerWatch` scheme. Do not omit its tests or replace them with a build-only action. Select actual cloud destinations; local simulator UUIDs have no meaning there.

No YAML file in this repository purports to create a native Xcode Cloud workflow. Initial workflows and source authorization are created in Xcode; after onboarding, Xcode/App Store Connect manages them. No signing keys or credentials belong in the repository.

## Verified status

The final watch redesign passes Scripts/verify.sh on iPad mini and Apple Watch Series 12 (42mm); the iPhone 17 Pro suite also passes: Debug/Release builds, formatting and strict lint, six Python tests, 38 portable Swift tests, 40 native unit tests per platform, six iOS UI tests and eight watch UI tests. The bounded native runner defaults to 600 seconds for the expanded suite and treats timeouts as failure. All eight watch UI tests also pass on 40mm and 49mm simulators; captures were inspected. Detailed evidence is in plans/active/watch-ui-redesign/context.md.

The earlier Aquilon development-signed local archive is at .build/Archives/FitnessTimer.xcarchive. An App Store submission or export is separate from a successful archive; this verification workflow performs no distribution.

App icons, the accent color and the dark launch screen live in the asset catalogs, and the App Store screenshots plus listing copy are committed under `Marketing/AppStore/` (see its README). The `FitnessTimerStore` and `FitnessTimerWatchStore` schemes exist only for `Scripts/store_screenshots.sh`; no Cloud workflow uses them. Uploading the assets to App Store Connect is a manual step that must be verified separately.

## Local equivalent

Install iOS and watchOS simulator runtimes in Xcode Settings → Components, then run:

```sh
Scripts/verify.sh
```

For an exact device pair of test destinations:

```sh
SIMULATOR_ID='<iPhone simulator UUID>' \
WATCH_SIMULATOR_ID='<Apple Watch simulator UUID>' \
Scripts/verify.sh
```

The watch app can run without launching the phone app; it does not synchronize workouts. Background/wrist-down time is reconciled when active again, with missed cues suppressed. Hardware audio/haptics, wrist-down behavior, signed distribution and App Store assets/review still require their own verification before publication.

References: [Apple's first-workflow guide](https://developer.apple.com/documentation/xcode/configuring-your-first-xcode-cloud-workflow), [custom build hooks](https://developer.apple.com/documentation/xcode/writing-custom-build-scripts), [adding a watch target](https://developer.apple.com/documentation/watchos-apps/setting-up-a-watchos-project).

Cloud verification succeeded on implementation commit `71bc0be`: [Default Build 10](https://appstoreconnect.apple.com/teams/c59896d1-d6b6-4977-9799-dbd15b80a36d/apps/6828951924/ci/builds/8d5e7205-fb37-4885-b54c-9e56a06fcd0e) passed build, required iOS tests on eight destinations, watch tests on two destinations, and Archive. The separate watch product’s [Default Build 9](https://appstoreconnect.apple.com/teams/c59896d1-d6b6-4977-9799-dbd15b80a36d/apps/6828952504/ci/builds/50c3eafb-65d8-4ece-8fa8-06c4b338459b) passed its watchOS build and required watchOS tests. Both repository Cloud status checks are successful. No distribution post-action ran.
