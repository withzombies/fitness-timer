# Aquilon signing and Xcode Cloud

## Project identity

| Setting | Value |
| --- | --- |
| Developer team | Aquilon Security, LLC — `ZHKQWG3G6W` |
| iPhone/iPad app | `dev.aquilon.fitnesstimer` |
| Embedded watch companion | `dev.aquilon.fitnesstimer.watchkitapp` |
| Embedded Live Activity extension | `dev.aquilon.fitnesstimer.widgets` |
| Signing | Automatic, inherited by every target |

Shared settings are configured in `Configuration/Shared.xcconfig`; target identity overrides live in `FitnessTimer.xcodeproj/project.pbxproj`. Xcode Cloud manages its build numbers. All three targets (the phone app, the watch app and the widgets extension) inherit the same version and build settings. The app uses no encryption beyond the OS and declares no non-exempt encryption.

## Repository support

`ci_scripts/ci_post_clone.sh` installs missing SwiftFormat/SwiftLint tools, logs their versions, and runs `Scripts/check_sources.sh`: the same formatting, strict lint, Python script tests and portable Swift tests that start `Scripts/verify.sh`. It stops on the first failure. Native iOS/watch unit and UI tests run through the workflow's Test actions, not through nested `xcodebuild` calls in a hook.

The native project, shared schemes, five test plans, and app Info.plist inputs are committed and ready at checkout. `FitnessTimer` tests the iOS app; `FitnessTimerWatch` tests the independent-running companion using the same domain/session test files. Both schemes archive Release builds. The iOS archive embeds the watch app for distribution together.

The tested local tools are SwiftFormat 0.64.0 and SwiftLint 0.64.1. Homebrew supplies missing cloud tools; their versions appear in each hook log. If tool updates change formatting, update the tools/source together and re-run all gates. Select Xcode 27.2 to match local verification; if unavailable, record the blocker rather than selecting another image. The deployment minimum remains iOS/watchOS 26.0.

## Workflow operation

Cloud access is active for [withzombies/fitness-timer](https://github.com/withzombies/fitness-timer). The Account Holder accepted the updated agreement. **External TestFlight is the automatic delivery workflow for every pushed branch and every tag.** It runs required iPhone, iPad and watchOS test actions and archives the phone app with its embedded watch companion and widgets extension. Newer pushes on the same branch cancel older branch-triggered builds.

The phone and watch products' standalone **Internal TestFlight Build workflows are disabled**. Both Default workflows are manual-only diagnostic workflows, preventing duplicate test matrices on each push. The phone Default keeps required iOS/watch tests and an archive with no distribution post-action; the watch Default keeps required watch tests. The redundant standalone Build actions were removed because testing builds its test products, and the phone archive builds the device app.

1. Push validated commits, including shared schemes and the post-clone hook.
2. Inspect External TestFlight's required phone/tablet/watch test results and its signed archive.
3. Confirm the exact build's processing and External Testers group delivery. External distribution remains subject to Beta App Review and actual tester membership.
4. Use the manual Default workflows for diagnosis without delivery. Do not infer test success from a build-only action.

## Workflow configuration

Use all branch changes and all tags for External TestFlight. Its test destinations are explicit simulator models, rather than the expanding Recommended device aliases. Current Cloud uses Latest Release: Xcode 27.2 (27B52), macOS 27.2.1 (26B131), and matching 27.2 runtimes. Local verification currently uses Xcode 27.2 RC (27B48); local results do not prove the final Cloud image passed.

| Action | Scheme | Configuration | Destination / purpose |
| --- | --- | --- | --- |
| Test | `FitnessTimer` | Debug | iPhone SE (3rd generation) and iPad Air 11-inch (M3), iOS 27.2; all iOS unit/UI tests |
| Test | `FitnessTimerWatch` | Debug | Apple Watch Series 12 (42mm), watchOS 27.2; shared unit and watch UI tests |
| Archive | `FitnessTimer` | Release | iOS generic device; signed iPhone/iPad app with embedded watch app and widgets extension |

The phone workflows already include both native test actions. Keep them required to pass. Do not add a duplicate automatically triggered watch workflow. Select actual Cloud destinations; local simulator UUIDs have no meaning there. The full local test plans remain unchanged, with no failures skipped or disabled. Reducing iOS destinations from eight to two removes 75% of repeated device/test executions; it does not promise a 75% reduction in wall time.

No YAML file in this repository purports to create a native Xcode Cloud workflow. Initial workflows and source authorization are created in Xcode; after onboarding, Xcode/App Store Connect manages them. No signing keys or credentials belong in the repository.

## Verification and distribution

The two Default workflows retain required native verification for manual diagnosis. Their former RC environment references on the watch product were invalid after the final Xcode release; they now use the supported Latest Release environment. The phone Default also archives with no distribution post-action.

| Workflow | Automatic start | Delivery |
| --- | --- | --- |
| Internal TestFlight Build (phone and watch) | Disabled | Retained for history; no new internal-only delivery |
| Default (phone and watch) | Manual only | Diagnostic tests; phone archive has no delivery post-action |
| External TestFlight | Every pushed branch change and every tag | Clean App Store eligible archive, same required tests, Internal Testers and External Testers group delivery, subject to Beta App Review |
| App Store Release | `release-*` tags | Clean eligible archive and required tests; GitHub submits its exact successful build for review and releases after Apple approval |

Cloud tag matching supports all tags or exact/prefix rules. A `release-*` tag starts both external TestFlight and App Store workflows. Both standalone Internal TestFlight Build workflows are disabled; automatic external phone distribution includes its embedded watch companion. The existing Internal Testers post-action within External TestFlight remains, so the owner can still access the same externally eligible build; it does not create an internal-only build. Cloud upload, group availability, action status and complete test results are verified separately: the first internal build became available while the public API still reported its tests running and post-action pending. At that time the internal group used manual distribution; no strict availability-after-tests guarantee is inferred from that observation.

Use a `release-<marketing version>` tag, such as `release-1.0.0`, after preparing that App Store version's metadata and setting the tagged code's marketing version. [The GitHub job](../.github/workflows/app-store-release.yml) waits for the App Store Release workflow's exact commit to succeed, then selects only its linked processed, eligible iOS build. [The submission helper](../Scripts/submit_release.py) attaches that build, sets `AFTER_APPROVAL` and submits through the modern review API. It hydrates exact linked build IDs because Cloud's related-build endpoint can retain empty upload placeholders. It never selects the app's latest unrelated build. A `workflow_dispatch` retry accepts an existing release tag. The job is bounded to 120 minutes; its Cloud/build wait defaults to 90 minutes.

Encrypted GitHub repository secrets `APPSTORE_CONNECT_API_KEY_ID`, `APPSTORE_CONNECT_ISSUER_ID` and `APPSTORE_CONNECT_API_KEY` supply authentication. No release tag or App Review submission was created during setup. Apple approval remains necessary.

Internal Testers contains the existing account holder. Its automatic distribution setting is enabled for Xcode/local uploads. Cloud Internal and External workflows explicitly target this group in their saved TestFlight post-actions; External also targets External Testers. The former manual group is retained as “Internal Testers (Previous Manual)” for history, with its tester and existing builds preserved. Group automatic distribution does not replace Cloud post-actions. Open TestFlight on a personal phone using the invited App Store Connect Apple ID to install FIT TMR. External Testers has no members and its public link is disabled; add intended testers before expecting external delivery. Beta review contact, no-sign-in instructions, description and feedback address are configured. Committed `TestFlight/WhatToTest.en-US.txt` supplies notes for future Cloud uploads and remains outside target resources.

The store version 1.0.0 has twelve localized listings, live support/privacy URLs, the age questionnaire, the review contact, screenshots in eleven languages, and Free/worldwide availability. Data Not Collected is published. See `Marketing/AppStore/release-preparation.md` for the selected build, current evidence and blockers. The helper fails on missing metadata. App icons, screenshots and listing copy remain under `Marketing/AppStore/`.

## Local distribution fallback

When Cloud compute is exhausted, use [local distribution](local-distribution.md) to verify, sign, upload to Internal TestFlight and explicitly promote that exact build. Cloud tag automation remains unchanged. Before Cloud delivers again, set its Next Build Number above the highest local upload. Each local upload prints its minimum next value. Local test evidence is recorded separately from Cloud run results.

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

Historical Cloud run IDs are recorded in `plans/active/cloud-distribution/context.md`. The November20 failure inventory and current workflow changes are recorded in `plans/active/cloud-test-efficiency/`.
