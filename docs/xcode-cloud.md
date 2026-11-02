# Aquilon signing and Xcode Cloud

## Project identity

| Setting | Value |
| --- | --- |
| Developer team | Aquilon Security, LLC — `ZHKQWG3G6W` |
| iPhone/iPad app | `dev.aquilon.fitnesstimer` |
| Embedded watch companion | `dev.aquilon.fitnesstimer.watchkitapp` |
| Version / initial build | `1.0.0` / `1` |
| Signing | Automatic, inherited by every target |

Shared settings are configured in `Configuration/Shared.xcconfig`; target identity overrides live in `FitnessTimer.xcodeproj/project.pbxproj`. Xcode Cloud manages its build numbers. Both app targets inherit the same version and build settings. The app uses no encryption beyond the OS and declares no non-exempt encryption.

## Repository support

`ci_scripts/ci_post_clone.sh` installs missing SwiftFormat/SwiftLint tools, logs their versions, and runs `Scripts/check_sources.sh`: the same formatting, strict lint, Python script tests and portable Swift tests that start `Scripts/verify.sh`. It stops on the first failure. Native iOS/watch unit and UI tests run through the workflow's Test actions, not through nested `xcodebuild` calls in a hook.

The native project, shared schemes, four test plans, and app Info.plist inputs are committed and ready at checkout. `FitnessTimer` tests the iOS app; `FitnessTimerWatch` tests the independent-running companion using the same domain/session test files. Both schemes archive Release builds. The iOS archive embeds the watch app for distribution together.

The tested local tools are SwiftFormat 0.64.0 and SwiftLint 0.64.1. Homebrew supplies missing cloud tools; their versions appear in each hook log. If tool updates change formatting, update the tools/source together and re-run all gates. Select Xcode 27.2 to match local verification; if unavailable, record the blocker rather than selecting another image. The deployment minimum remains iOS/watchOS 26.0.

## Workflow operation

Cloud access is active for [withzombies/fitness-timer](https://github.com/withzombies/fitness-timer). The Account Holder accepted the updated agreement. The iOS product's Default workflow now contains required Test actions for FitnessTimer (recommended iPhones and iPads) and FitnessTimerWatch (recommended Apple Watches), using scheme settings. Default also archives FitnessTimer with Distribution Preparation set to None and no distribution post-action. It runs for main changes and pull requests targeting main. A build-only run does not prove either Test action passed. The watch product’s separate Default workflow also requires a watchOS Test action using `FitnessTimerWatch` and recommended Apple Watches; it must not duplicate the iOS scheme.

1. Push validated commits, including shared schemes and the post-clone hook.
2. Start Default on the intended branch for required iOS/iPad/watch tests.
3. Inspect Default’s Archive action for the signed iOS archive containing the watch companion. This workflow has no distribution post-action.
4. Inspect results for both Test actions and Archive; retain the commit SHA and build links. Do not infer test success from a build-only action.

## Workflow configuration

Use `main` changes and pull requests targeting `main` as start conditions. Choose the Xcode 27.2 image and matching simulator runtimes from the cloud UI.

| Action | Scheme | Configuration | Destination / purpose |
| --- | --- | --- | --- |
| Test | `FitnessTimer` | Debug | Available iPhone and iPad simulators; all iOS unit/UI tests |
| Test | `FitnessTimerWatch` | Debug | Available Apple Watch simulator; shared unit and watch UI tests |
| Archive | `FitnessTimer` | Release | iOS generic device; signed iPhone/iPad app with embedded watch app |

If the UI offers one platform/scheme per workflow, create an additional watch Test workflow with the same start conditions and `FitnessTimerWatch` scheme. Do not omit its tests or replace them with a build-only action. Select actual cloud destinations; local simulator UUIDs have no meaning there.

No YAML file in this repository purports to create a native Xcode Cloud workflow. Initial workflows and source authorization are created in Xcode; after onboarding, Xcode/App Store Connect manages them. No signing keys or credentials belong in the repository.

## Verification and distribution

The native migration and Swift-settings changes passed local Debug/Release builds, formatting and strict lint, 43 portable tests, 45 native unit tests per platform, 11 iOS UI tests and eight watch UI tests. Small-phone and iPhone 16 rotation/accessibility checks passed. Both screenshot plans produced 11 valid outputs in temporary storage without changing marketing assets. Evidence lives in `plans/active/native-xcode-project/`.

On native-project commit `193600f`, internal TestFlight version **1.0.0 (12)** is processed and available to the Internal Testers group. Exact build tester notes were saved and verified. The watch Default Build 11 passed all 52 tests. Phone Default Build 13 and Internal Build 12 each reported one `XCUIApplication.launch()` background-assertion error on a different iOS destination; their other tests passed. Those Cloud failures remain recorded and are being investigated; local success and successful upload do not prove the Cloud iOS test gate passed.

The two Default workflows retain required native build/test verification; the iOS Default also archives with no distribution post-action. All workflows use pinned Xcode 27.2 RC (27B48) and matching macOS RC.

| Workflow | Automatic start | Delivery |
| --- | --- | --- |
| Internal TestFlight Build | Every pushed branch change; auto-cancel off | Clean phone archive with embedded watch app, required iPhone/iPad/watch tests, Internal Testers group delivery |
| External TestFlight | Every tag | Clean App Store eligible archive, same required tests, Internal Testers and External Testers group delivery, subject to Beta App Review |
| App Store Release | `release-*` tags | Clean eligible archive and required tests; GitHub submits its exact successful build for review and releases after Apple approval |

Cloud tag matching supports all tags or exact/prefix rules. A `release-*` tag starts both external TestFlight and App Store workflows. The watch product's older Internal TestFlight Build remains manual-only; automatic phone distribution includes its embedded watch companion. Cloud upload, group availability, action status and complete test results are verified separately: the first internal build became available while the public API still reported its tests running and post-action pending. At that time the internal group used manual distribution; no strict availability-after-tests guarantee is inferred from that observation.

Use a `release-<marketing version>` tag, such as `release-1.0.0`, after preparing that App Store version's metadata and setting the tagged code's marketing version. [The GitHub job](../.github/workflows/app-store-release.yml) waits for the App Store Release workflow's exact commit to succeed, then selects only its linked processed, eligible iOS build. [The submission helper](../Scripts/submit_release.py) attaches that build, sets `AFTER_APPROVAL` and submits through the modern review API. It hydrates exact linked build IDs because Cloud's related-build endpoint can retain empty upload placeholders. It never selects the app's latest unrelated build. A `workflow_dispatch` retry accepts an existing release tag. The job is bounded to 120 minutes; its Cloud/build wait defaults to 90 minutes.

Encrypted GitHub repository secrets `APPSTORE_CONNECT_API_KEY_ID`, `APPSTORE_CONNECT_ISSUER_ID` and `APPSTORE_CONNECT_API_KEY` supply authentication. No release tag or App Review submission was created during setup. Apple approval remains necessary.

Internal Testers contains the existing account holder. Its automatic distribution setting is enabled for Xcode/local uploads. Cloud Internal and External workflows explicitly target this group in their saved TestFlight post-actions; External also targets External Testers. The former manual group is retained as “Internal Testers (Previous Manual)” for history, with its tester and existing builds preserved. Group automatic distribution does not replace Cloud post-actions. Open TestFlight on a personal phone using the invited App Store Connect Apple ID to install FIT TMR. External Testers has no members and its public link is disabled; add intended testers before expecting external delivery. Beta review contact, no-sign-in instructions, description and feedback address are configured. Committed `TestFlight/WhatToTest.en-US.txt` supplies notes for future Cloud uploads and remains outside target resources.

The store draft matches version 1.0.0 with twelve localized listings, live support/privacy URLs, age questionnaire, supplied review contact, 121 uploaded screenshots in eleven languages, and Free/worldwide availability. All132 locale-specific placements are ACTIVE and verified in order. Data Not Collected is published. Eligible local build1.0.0(42) remains selected on the draft. Newer local build1.0.0(50) is available internally and waiting for external TestFlight review;42’s pending beta submission was withdrawn without expiring the build; owner EU DSA verification remains. See `Marketing/AppStore/release-preparation.md` for current evidence and blockers. The helper fails on missing metadata. App icons, screenshots and listing copy remain under `Marketing/AppStore/`.

## Local distribution fallback

When Cloud compute is exhausted, use [local distribution](local-distribution.md) to verify, sign, upload to Internal TestFlight and explicitly promote that exact build. Cloud tag automation remains unchanged. Synchronize its next build number before returning to Cloud delivery: after local build50 it must be at least51. Next Build Number51 was saved and reloaded successfully. Local test evidence is recorded separately from Cloud run results.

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

Current Cloud run IDs and verified outcomes are recorded in `plans/active/cloud-distribution/context.md`.
