# Context

2026-10-31. User explicitly authorized TestFlight distribution and requested delegation. Parent owns native-project migration and repository-wide docs/scripts. This agent owns remote Cloud setup and these task records only.

## Research read completely
- https://developer.apple.com/documentation/xcode/distributing-your-xcode-cloud-builds-through-testflight — distribution workflow requires archive and app record; internal post-action requires group.
- https://developer.apple.com/documentation/xcode/xcode-cloud-workflow-reference — branch/tag triggers, clean external builds, actions, distribution post-actions.
- https://developer.apple.com/help/app-store-connect/test-a-beta-version/add-internal-testers/ — internal group, eligible account roles; Cloud build group assignment needs explicit setup.

Read public API CiWorkflow, CiAction and workflow update schemas too: post-actions are absent from public workflow API. Parent must use available computer UI to configure distribution post-actions. Child has no computer-use tool.

## Baseline
- FIT TMR app 6828951924, Cloud product 45bac407-b8af-4ddf-bdda-b4a792a3ba99. Default 8214A7F2-0C96-4284-B506-E3186B4FEB10; Internal TestFlight Build AF2465EB-0763-4FCC-862C-47F036DB91A6.
- Watch app 6828952504, product 761a83e8-7a52-493f-810f-2f28a7de79a0. Default 2A99C532-B4C1-4854-A06C-F45BEBFAFA81; Internal TestFlight Build 1894665A-C690-4BDF-AF09-EF8FEB046C0F.
- All use Latest Release, currently Xcode 27.1 (27A9275). Pinned Xcode 27.2 RC (27B48) is offered as 087de4f9-73fd-4cdc-be8b-3c0a3632b15e.
- Both Internal TestFlight Build workflows are enabled manual-only archives with INTERNAL_ONLY audience. iOS Default archives without distribution and tests recommended iPhones/iPads/Watches. Watch Default builds/tests recommended watches.
- iOS app has zero builds and zero beta groups. Repository has zero tags.
- Authenticated public API access confirmed; key material remains outside repository/output. Raw public response evidence under ignored .build/cloud-distribution/.

## Remote configuration applied and read back

All four pre-existing workflows are pinned to Xcode 27.2 RC / 27B48 and macOS Golden Gate 27.2 RC / 26B118 (macOS ID 647ea22b-cf41-4752-8bb8-b4d2309fd8d1). Required Default actions, destinations, start conditions and archive behavior were preserved.

| Workflow | ID | Trigger | Archive audience | Required tests |
| --- | --- | --- | --- | --- |
| Internal TestFlight Build (iOS) | AF2465EB-0763-4FCC-862C-47F036DB91A6 | Every branch change; manual branch; auto-cancel off | INTERNAL_ONLY | FitnessTimer on recommended iPhones/iPads; FitnessTimerWatch on recommended watches |
| External TestFlight | 7c32d286-8eb3-4500-8ee6-087ab246af9f | Every tag; manual tag; auto-cancel off | APP_STORE_ELIGIBLE | Same required tests |
| App Store Release | de17d97c-861e-4bfb-a4cb-8223dad0baa6 | Tags beginning release-; manual matching tag; auto-cancel off | APP_STORE_ELIGIBLE | Same required tests |

All distribution workflows perform clean builds. Internal Testers group c69f4ea2-a3d8-4ccb-914e-de45024d6711 was created for app 6828951924. External Testers group 9f47f528-64ad-4bc0-853e-0c9c678a6c1c was created with public link disabled. Both initially have no testers; the account has one eligible ASC user (the Account Holder). No unsolicited tester invitations were sent by this agent. Parent is configuring post-actions through the UI.

User chose release-* as the store tag convention. Apple CiTagPatterns supports all-tags, exact names and prefixes only; it has no exclusion/negative pattern. Parent accepted external distribution for ALL tags (including release-*), matching the original request, with an additional store workflow on release-* tags. This intentionally means two tagged builds for a release tag.

## Remaining approval/metadata requirements

Public workflow API does not expose distribution post-actions. Creating an archive with APP_STORE_ELIGIBLE is not itself proof of upload or distribution. UI post-actions still require setup/readback. No Cloud run on the new native implementation has started yet; awaiting parent-validated commit SHA.

Read-only ASC inspection: iOS draft version 1.0 is PREPARE_FOR_SUBMISSION with AFTER_APPROVAL release, copyright unset; app age rating unset. Beta review contact name/phone/email and demo requirement/notes are unset, and there are no beta localizations. External group has no testers. These need truthful values and Apple review before external availability or a first App Store release can succeed; do not fabricate contact information or claim workflow upload is a public release. New native marketing version 1.0.0 should be aligned with the draft before store submission.

References for API limitations: https://developer.apple.com/documentation/appstoreconnectapi/citagpatterns/patterns-data.dictionary and https://developer.apple.com/documentation/appstoreconnectapi/ciworkflow/attributes-data.dictionary .

## Internal post-action and tester

Parent saved and read back UI post-action `TestFlight Internal Testing - iOS`, artifact `Archive - iOS`, targeting Internal Testers. Save became disabled after successful save. Observed workflow URL: https://appstoreconnect.apple.com/teams/c59896d1-d6b6-4977-9799-dbd15b80a36d/apps/6828951924/xcode-cloud/products/45bac407-b8af-4ddf-bdda-b4a792a3ba99/workflows/AF2465EB-0763-4FCC-862C-47F036DB91A6 .

At parent's explicit request, added the existing sole ASC account holder Ryan Stortz as an internal tester through documented `POST /v1/betaTesters`, using the account's existing email and the internal group relationship. No new ASC user or external tester was created. Group readback contains tester d4496339-5aa0-4956-8cba-3379e50510ec, state NOT_INVITED because no build is available yet. Initial app-scoped betaTesters GET returned 403 (relationship permits DELETE only); documented top-level filter query and betaGroups/{id}/betaTesters work.

## External metadata and store draft

Parent saved and refreshed external UI post-action `TestFlight External Testing - iOS`, artifact Archive - iOS, group External Testers (0 members). Restrict Editing is enabled as required by ASC for this distribution post-action. After user supplied beta review contact, the API saved and read back contact fields, `demoAccountRequired=false`, offline/watch independence review instructions, and an en-US beta description from committed listing.md with the supplied feedback email. Private contact values are intentionally omitted from task records. Parent refreshed UI and confirmed the missing test-information warning is gone; Save is disabled.

Per parent instruction, safely edited the existing PREPARE_FOR_SUBMISSION iOS draft from 1.0 to 1.0.0, matching native marketing settings. Added company copyright (2026 Aquilon Security, LLC), AFTER_APPROVAL release, committed description/keywords/promotional text/subtitle and supplied contact/no-sign-in review detail. Read back all changes. No App Review submission or release tag was created. URLs were not invented.

## Release helper implementation and evidence

New files: Scripts/submit_release.py; Scripts/tests/test_submit_release.py; .github/workflows/app-store-release.yml. The GitHub job starts on release-* pushes or manual retry for an existing release tag. It checks out the event commit (or named existing tag for a retry), runs focused tests, installs PyJWT[crypto] 2.15.1, and waits up to 90 minutes for App Store Release's exact source SHA to succeed and its linked iOS build to finish processing with APP_STORE_ELIGIBLE audience. Tag suffix must equal the uploaded marketing version. It requires an existing App Store version with matching prepared metadata, attaches only that selected build, sets AFTER_APPROVAL, and uses current reviewSubmissions/reviewSubmissionItems APIs to submit. It never selects the latest global build, submits unrelated draft items, creates metadata/contact guesses or bypasses Apple review. Same-build retries are idempotent. API failures surface as failed GitHub jobs; manual retry remains available.

Three APPSTORE_CONNECT_* repository secrets were configured for withzombies/fitness-timer via stdin from already-working local auth. Secret values never appeared in output or files committed to the repository. Official checkout/setup-python actions are pinned to verified v6 SHAs. Concurrency prevents overlapping runs for the same tag; different versions still need prepared metadata and Apple's one-version-at-a-time review rules.

RED evidence: missing helper failed before implementation (.build/cloud-distribution/release-red.log); nullable unrelated draft item and queued null source commit failed before their guards (release-null-item-red.log, release-queued-red.log). Final focused tests: 17 passing; whole Python suite: 34 passing; actionlint: zero diagnostics. Read-only helper API authentication, Cloud-build relationship query and review submission query succeeded against real ASC. No actual review submission has been tested because there is no release tag or uploaded eligible build yet.

Additional primary sources read for helper: Apple ReviewSubmission create/update schemas, ReviewSubmissionItem create schema, CiBuildRun builds relationship and Build attributes; GitHub Actions event/checkout docs; PyJWT installation/ES256 guidance. URLs: https://developer.apple.com/documentation/appstoreconnectapi/post-v1-reviewsubmissions ; https://developer.apple.com/documentation/appstoreconnectapi/reviewsubmissionitem ; https://developer.apple.com/documentation/appstoreconnectapi/cibuildrun/relationships-data.dictionary/builds-data.dictionary ; https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows ; https://pyjwt.readthedocs.io/en/latest/installation.html .

## Proposed docs/xcode-cloud.md distribution section

### Distribution policy

The two Default workflows remain required build/test verification; the iOS Default also archives without distribution. All workflows use pinned Xcode 27.2 RC (27B48) and matching macOS RC.

| Workflow | Automatic start | Delivery |
| --- | --- | --- |
| Internal TestFlight Build | Every pushed branch change; auto-cancel off | Clean phone archive with embedded watch companion; required iPhone/iPad/watch tests; configured Internal Testers delivery |
| External TestFlight | Every tag | Clean App Store eligible archive, same required tests, then External Testers group, subject to Beta App Review |
| App Store Release | Tags beginning release- | Clean eligible archive and required tests; GitHub submits its exact build for App Review and releases automatically after approval |

Cloud tag matching supports all tags or exact/prefix rules, so a release-* tag intentionally starts both External TestFlight and App Store Release. The watch product's older Internal TestFlight Build remains manual-only; automatic distribution uses the embedded watch companion in the phone archive.

Use a release-<marketing version> tag, for example release-1.0.0, only after the matching App Store version's metadata is prepared and the tagged code contains that marketing version. The GitHub workflow .github/workflows/app-store-release.yml waits for App Store Release's exact commit to pass and selects only its linked processed, eligible iOS build. Scripts/submit_release.py then attaches that build, sets AFTER_APPROVAL and submits with the modern review API. A workflow_dispatch retry accepts an existing release tag. Three encrypted APPSTORE_CONNECT_* GitHub repository secrets supply API authentication. The job is bounded to 120 minutes; its Cloud/build wait defaults to 90 minutes. No release tag was created during setup.

Internal Testers currently contains the existing account holder. External Testers has no members and its public link is disabled: external distribution cannot reach anyone until intended testers are added. Beta review contact, no-sign-in instructions, en-US description and feedback address are configured. External builds may require Apple approval.

The iOS store draft now matches 1.0.0, includes committed listing copy, company copyright and supplied review contact, and uses automatic release after approval. First App Store submission still needs truthful support/privacy URLs, age-rating and privacy declarations, screenshots and any remaining availability/compliance requirements in App Store Connect. These values are not invented by the helper. Apple returns actionable validation failures when metadata is incomplete. Upload, submission and approval are distinct states; a successful archive alone proves none of them.

## Automatic TestFlight tester notes

Added root-level TestFlight/WhatToTest.en-US.txt with grounded instructions for the four modes, adjustments, audio/mute, rotation/accessibility/folding layouts and the independent foreground-only watch session. It sits beside FitnessTimer.xcodeproj and outside every synchronized source root, so no app target copies it as a resource. Apple's documented Cloud convention automatically imports the committed file into each uploaded build's What to Test field. No hook or artificial bootstrap test was added. Read complete primary guide: https://developer.apple.com/documentation/xcode/including-notes-for-testers-with-a-beta-release-of-your-app . Actual import will be checked on the processed internal build.

## First migrated Cloud runs (in progress)

Parent pushed fully locally verified native-project commit 193600f86174a876831db6335d58cae1668aa93e after the user prioritized personal-phone TestFlight availability. All three workflows triggered automatically; no duplicate manual runs were created:
- Internal TestFlight Build12: 729a38d2-81e9-4e48-b709-d551ec821fe6. Archive and required iOS/watch tests running; API exposes pending TestFlight Internal Testing - iOS post-action.
- Phone Default Build13: 77e9c8e7-ccc7-405b-a80d-4983375ee4c0. Build, Archive and required iOS/watch tests running.
- Watch Default Build11: 6e2ad787-bbe4-4e5d-9377-4a262f183c23. Required watch build and tests running.

This first native commit precedes the new notes file. On processing, add/read back the same tester text through the documented betaBuildLocalization `whatsNew` field for the exact internal build, rather than waiting for a later code commit. Future commits include the automatic notes convention. Internal group's existing account holder is verified; beta state remains NOT_INVITED until a build becomes available.

## Internal TestFlight availability proved

Build 1.0.0 (12), ID87a87ef6-3ab6-4968-8937-f1d033c9b801, uploaded from native commit193600f, is VALID, INTERNAL_ONLY, minimum iOS26.0, and declares no nonexempt encryption. Internal Testers group contains that exact build. BuildBetaDetail reports IN_BETA_TESTING and autoNotifyEnabled=true. Existing account holder remains in the internal group; aggregate tester state is INSTALLED. This proves availability, not a separate physical-device verification of this exact build. Internal groups have no public join link. Parent told user to open TestFlight with the account's Apple ID.

Because193600f predates the committed notes candidate, used documented betaBuildLocalization whatsNew field to save the en-US What to Test text on exactbuild12. Readback matches TestFlight/WhatToTest.en-US.txt byte-for-byte after trimming trailing newline. Evidence: ignored .build/cloud-distribution/internal-build12-verified.json, internal-build12-notes-verified.json and internal-group-builds-latest.json.

The live Cloud related-build endpoint retained null upload placeholders even after the direct build resource and beta group showed VALID. Added RED regression release-hydrate-red.log and hardened helper to hydrate only those exact linked build IDs before eligible/version selection. No global/latest-build fallback exists. Previous nullable metadata regressions remain. Final release tests20 focused; all37 Python tests and actionlint pass. Native Default13 and watch Default11 tests remain in progress at this checkpoint; no successful Default claim yet.

Native193600f watch product Default Build11 completed SUCCEEDED: required watch Build and Test passed, with52 successful API test-result entries including WatchWorkoutTests and shared unit suites. API destination display labels were inconsistent with the configured WATCHOS/FitnessTimerWatch/recommended-watch action, so no exact-device claim is based on those labels. PhoneDefault13 Build/Archive/watch Test passed; iOS Test still running at this checkpoint. Internal12 watch Test passed; iOS Test still running.

Internal group access audit: hasAccessToAllBuilds=false (already), confirmed with direct group GET. No flag change was necessary or made. Build12 was available while Cloud's public API still reported iOS tests RUNNING and distribution post-action PENDING. That API also retained stale related-build placeholders, so no strict distribution ordering claim follows from the public action display. Document archive upload/group delivery and required test results separately; do not promise personal internal availability waits for every native Cloud test. First build's source had full successful local gates before push.

## First Cloud iOS failure (must not claim full gate success)

PhoneDefault13 and Internal12 completed FAILED in required iOS Test. Both report LaunchTests.testAmrapRoundControls(), LaunchTests.swift102, `app.launch()`: Failed to get background assertion for target app; no failure details. Default13 failed on iPad mini6; Internal12 failed on iPhone16Pro; the same test passed on the other7 destinations in each run. Each iOS action has54 SUCCESS plus1 MIXED test-result entries (55 total); watch Test/Build and iOS Build/Archive succeeded. Internal distribution post-action finished SKIPPED, yet the already processed build12 remained available in Internal Testers. This confirms availability is not a proof of all native Cloud tests passing. No tests were skipped/disabled or weakened by the agent. Failure occurs before AMRAP product assertions, so app behavior root cause is not established; investigate launch diagnostics or use a clean latest-implementation run rather than guess at a product fix. Parent informed immediately. Evidence is under ignored .build/cloud-distribution/PhoneDefault13-iOS-* and Internal12-iOS-* .

## Final implementation runs and automatic notes

Final implementation SHA41b69e84b0f3e766390fd747d16644f91bd16c50 triggered all three workflows without manual duplicates:
- Internal Build14: 55661d65-cb62-4ce1-a0dd-4b2584ac45c5.
- Phone Default Build15: 752bc83c-2b11-4a09-8355-18842937bfd7.
- Watch Default Build12: f002fe4c-d475-4c22-88ff-9dc50b6af487.

Exact final internal build IDca827a04-655a-4264-af8b-4d975b06d323 is VALID, marketing1.0.0/build14, READY_FOR_BETA_TESTING. Checked-in TestFlight/WhatToTest.en-US.txt imported automatically and exact en-US readback matches; no manual notes mutation was used for14. At this checkpoint its archive succeeded, native tests are running, and Internal Testers still contains only12.

## Typed pending-upload guard (not yet committed)

Observed real final-build registration window: Cloud linked the build ID before GET /v1/builds/{exactID} existed (404), then direct GET succeeded next poll. Parent authorized a minimal guarded wait. Added typed AppStoreAPIError preserving HTTP status; only404 from the exact Cloud-linked build hydration returns to the existing bounded poll. Authorization errors, other statuses, missing workflow resources and all mutations still propagate failure. No app code changed and no current Cloud runs were cancelled. RED logs release-registration-404-red.log and release-registration-404-guard-red.log confirm initial missing typed error then actual pending-upload exception; GREEN23 release-focused /40 total Python tests pass and actionlint has zero diagnostics. Parent will include patch/evidence in a later commit after final app verification.

## Final implementation internal build passed

Internal14 on41b69e84b0f3e766390fd747d16644f91bd16c50 completed SUCCEEDED: Archive, required iOS Test, required watch Test and internal TestFlight post-action all succeeded. Build1.0.0(14), ca827a04-655a-4264-af8b-4d975b06d323, is IN_BETA_TESTING and explicitly in Internal Testers alongside12. Automatic en-US notes import is verified. Final watch Default12 also completed SUCCEEDED with53/53 successful results including TimerIsolationTests and WatchWorkoutTests.

PhoneDefault15 failed a different UI assertion: LaunchTests.testRotationPreservesPausedSession, line125 resume.isHittable immediately after direct orientation assignment. It failed on iPad mini6 and iPhone16ProMax; six other destinations passed. Original app.launch background assertion did not recur in this run. Parent owns investigation/fix and a successful phone Default rerun remains required. Do not claim both final Defaults passed yet.

## Definitive Cloud capacity blocker — 2026-10-31

Parent inspected the authenticated Safari Xcode Cloud Builds UI. The banner title, quoted verbatim, is **“Usage Limit Reached”**. Parent reports that the banner identifies Aquilon Security LLC's monthly usage limit as reached, displays a November18 reset, and offers an upgrade through the Apple Developer app to continue. This is direct UI evidence of an account-capacity blocker, beyond the API's uninformative cancellation reasons. Parent did not click Start Build after seeing the banner and made no subscription, financial, or workflow-configuration changes.

The single authorized manual phone Default API start attempt on stable main6c56f59e611e16b936eef0c467afe220c030cd3a returned HTTP500 UNEXPECTED_ERROR. Two subsequent history reads confirmed no run newer than Default23 was created. No POST retry or additional manual run was attempted. Request and read-only confirmation evidence are in ignored .build/cloud-distribution/manual-phone-default-request.json, manual-start-after-500-runs.json and manual-start-after-500-confirmation.json. Child had no CUA UI tool; parent performed the authoritative UI check.

Latest exact076ca81 results: watch Default15 SUCCEEDED (100 successful test-result entries); phone Default21 and Internal20 were CANCELED with no iOS completion result. The subsequent6c56f59 automatic runs Internal22 / phone Default23 / watch Default16 canceled before startedDate/actions existed. Their cancelReason values are null. These cancellations must not be reported as test failures or successful Cloud verification. Both Default workflows have **not** been fully verified for the completed migration. Do not mark that acceptance item complete.

Latest available personal TestFlight remains **1.0.0(14)**, build IDca827a04-655a-4264-af8b-4d975b06d323, VALID/IN_BETA_TESTING in Internal Testers with automatic en-US tester notes. Build12 also remains available. Build20 processed successfully but was never delivered to the tester group because its workflow was canceled.

All workflows remain preserved and enabled, pinned Xcode27.2RC(27B48). Read-only audit confirms Internal's all-branch trigger autoCancel=false; Default main triggers autoCancel=true. No further run attempts will be made while capacity is exhausted. Completion requires capacity to reset or an account-owner plan change; no plan change is authorized or performed by this task. Parent continues local verification independently.
