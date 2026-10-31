# Context and evidence

2026-10-31: clean starting tree; installed Xcode 27.2 (27B48), Swift 6.4.2. iOS 26.5/27.2, native Duo 27.2 and watchOS 27.2 simulators present. Baseline target membership/metadata and portable test inventory in baseline.md; raw original project/settings in ignored `.build/native-migration/`.

## Study

Searched Apple primary sources, then read the complete Apple guides (downloaded Markdown to ignored task storage), the complete synchronized-folder object definitions and SE-0466. Studied public examples rather than proprietary source.

- https://developer.apple.com/documentation/xcode/managing-files-and-folders-in-your-xcode-project — native folders minimize project churn; configuration inputs are navigator-only groups.
- https://raw.githubusercontent.com/CocoaPods/Xcodeproj/master/lib/xcodeproj/project/object/file_system_synchronized_root_group.rb and file_system_synchronized_exception_set.rb — native root groups, target references and membership exclusion shape.
- https://developer.apple.com/documentation/xcode/organizing-tests-to-improve-feedback — explicit default plans, scheme/target selection; coverage and screenshot selections preserved.
- https://developer.apple.com/documentation/xcode/writing-custom-build-scripts — post-clone source checks, executable hook, errors propagate; no nested native test actions.
- https://developer.apple.com/videos/play/wwdc2025/268/ and https://raw.githubusercontent.com/swiftlang/swift-evolution/main/proposals/0466-control-default-actor-isolation.md — explicit nonisolated APIs, separate actors for blocking work, `.defaultIsolation(nil)` supported since tools 6.2.
- Installed Xcode 27.2 project templates inspected for recommended settings and MainActor defaults. Native project upgrade metadata is 2720.

## Implementation

The six original target identifiers/dependencies and embed phase remain. Five synchronized roots include shared unit sources on both platforms. The watch shares the phone root with membership exclusions for phone app/assets/views/screen-awake adapter. New shared files require membership review. Existing file/build entries removed; resources remain automatically included. Configuration files are outside buildable roots. Old plist literals were 1.0/1 despite marketing settings 1.0.0/1; checked-in inputs now substitute both settings consistently. Four plans keep ordinary screenshot exclusions and screenshot-only inclusion; all targets serial, coverage on ordinary plans, 600-second allowances.

`Scripts/verify.sh` and screenshot capture explicitly select named plans. `STORE_OUTPUT_DIR` allows temporary composition output. Native project and plans discovered with xcodebuild successfully. Full validation pending.

User follow-up delegates Cloud internal TestFlight per build, external per tag, App Store per release tag. No tags exist; release tag convention requested asynchronously. Distribution task is separate; Default validation requirements remain.

## Native migration verification

`Scripts/verify.sh` exit 0, log `.build/native-migration/native-verify.log`: format and strict lint clean; 17 baseline Python tests (34 including delegated release helper tests rerun separately); 42 portable Swift tests; 44 native unit tests per platform; 11 iOS and 8 watch UI tests; Debug/Release builds for both schemes. Destinations iPhone 17 Pro (iOS 26.5), Watch Series 12 42mm (watchOS 27.2). No source compiler/linter warnings. Runtime emits Apple debugger/duplicate accessibility class diagnostics, with tests passing.

Clean staged checkout `.build/native-checkout/` started with no `.build` or generated plist inputs and PATH limited to system binaries (no generator executable). All six targets/four schemes/four plans discovered, Debug/Release builds for both platforms passed, log `.build/native-migration/clean-build.log`. Compiled Swift source lists match baseline for all six targets (19/16 app sources, shared eight unit files, five/three UI files). Debug and Release phone bundles contain the watch companion, four fonts, both licenses, three sounds and asset catalogs. Identifiers, setting-derived 1.0.0/1, minimum26.0, scene/orientation/launch data and independent watch flags verified. No configuration inputs ship as resources.

Initial build exposed a native folder-exception detail: App must exclude `App/FitnessTimerApp.swift` explicitly; a bare directory entry did not exclude its descendant. Corrected before the successful gates.

## Swift-settings migration

Additional primary study: Swift Evolution SE-0444 (member-import visibility), SE-0449 (nonisolated type/extension cutoff) and SE-0466 (module default actor isolation), with full proposal text retrieved to ignored task storage. Swift 6 already enables three approachable features; the tools-6.2 harness explicitly opts into remaining InferIsolatedConformances and NonisolatedNonsendingByDefault, plus MemberImportVisibility and `.defaultIsolation(nil)`. Native apps set MainActor, four test targets nonisolated; complete checking/warnings-as-errors remain.

RED: added TimerIsolationTests actor-worker regression and enabled intended native settings, then build-for-testing failed as expected: SoundAsset.url was inferred MainActor and inaccessible to the separate playback actor (`concurrency-red.log`). GREEN: explicit nonisolated domain/timer values (including ClockText/summary extension, status and sound asset) and audio protocol restore synchronous cross-actor access; actor implementations and MainActor session/platform adapters remain unchanged. Focused native actor-worker test passed on Duo (`TimerIsolationGreen.xcresult`); all43 portable tests passed with the new harness settings. Native build emitted no compiler warnings or import diagnostics, so no speculative imports were added. Full final native gates pending.

Final Swift-settings gate `Scripts/verify.sh` exited 0 on Duo27.2 and Watch Series12 42mm27.2 (`swift-verify.log`): format/strict lint 0;34 Python at gate start,36 after delegated release regressions were rerun;43 portable;45 native unit tests each platform;11 iOS and8 watch UI tests;Debug/Release builds both platforms. No compiler/linter warnings. Both small-phone SE3 and actual iPhone16 simulator LayoutTests passed all4 tests (all modes/rotations, completion, pause preservation and largest accessibility subtitle), `NativeSmallPhoneLayout.xcresult` and `NativeiPhone16Layout.xcresult`, `layout-matrix.log`. Additional native Duo matrix and screenshot compositions are in progress.

## Screenshot and Cloud progress

`STORE_OUTPUT_DIR=.build/native-migration/store-output Scripts/store_screenshots.sh` exited 0. Both named screenshot plans passed (the unchanged platform guards skip iPad-only cases on phone and phone-only cases on iPad). Eleven generated outputs passed `store_assets.py check`; representative phone/iPad/watch images were inspected and watch layout compared with the committed reference. Marketing assets remain unchanged.

The first coordinated Duo matrix was stopped (exit75) before its routine600-second per-test allowance expired; eight native pose gates had been reached without product assertion failures. Restarted the complete12-pose matrix with explicit1800-second default/maximum test allowances and runner bound. Ordinary plans retain600 seconds; no test disabled. Final run `.build/Results/NativeDuoMatrixBounded.xcresult`, log `duo-matrix-bounded.log`, in progress.

Native commit193600f was pushed for the personal-phone priority. Internal TestFlight1.0.0(12) is VALID, INTERNAL_ONLY, IN_BETA_TESTING and assigned to the existing account holder; notes verified. Watch Default11 passed52 tests. Phone Default13 and Internal12 each had one first-test app.launch background-assertion failure on different destinations before AMRAP assertions, with other cases passing. Root cause is being investigated without altering tests. Swift-settings commit90c3710 passed full local gates; next Cloud validation will use that implementation plus the separately tested distribution automation.

## Cloud rotation regression

RED: Default15 on41b69e8 failed existing LaunchTests.testRotationPreservesPausedSession at125 on iPadmini6 and iPhone16ProMax; Internal14 passed the identical case on all8destinations. Diagnostic frames confirm intermediate presentation transforms: a native346×72 Resume button became1.83×353.41 with hitpoint(-1,-1), while the phone control transformed offscreen. The bare test assigned physicalorientation then immediately asserted UIhit-testing. The stronger LayoutTests rotationcase passed both devices because it already waits for stable actual viewport geometry.

Studied complete Apple primary guides for asynchronous expectations, XCUIDevice.orientation and XCTNSPredicateExpectation (Markdown retrieved to taskstorage), and compared the existing bare LaunchTests rotation loop, LayoutTests stable-frame helper and shared LayoutAssertions. Apple notes physicalorientation is not the app interface orientation. Minimal fix: extract the existing5-second actual-viewport predicate into LayoutAssertions.rotateAndWaitForLayout and reuse it in both suites. All pause/time/hittable assertions remain. No sleep, launch retry, skip, animation suppression or app change. Verification pending.

## Current-checkout verification and IDE diagnostics

Other work landed on main during the longer verification (persistence, presets, haptics, Spanish localization and audio cleanup). Keep historical43/45 counts tied to their recorded SHAs; they do not describe the newer checkout. The remaining changes here preserve those additions.

The reported withCleanStore errors were stale Xcode predicted diagnostics. The helper exists in the synchronized UI-test root with no exclusion. A completely fresh build-for-testing in `.build/CleanStoreValidation` explicitly compiled XCUIApplication+CleanStore.swift and passed with zero warnings/errors (`clean-store-build.log`). Clean Build Folder and Build For Testing in the actual Xcode project then succeeded, and the issue navigator no longer contained any withCleanStore diagnostic. No duplicate helper or membership workaround was introduced. Xcode serialized its project into its standard commented format; parsed-object comparison confirms unchanged target IDs/settings/dependencies/membership after normalizing omitted empty collections and equivalent product file-type representation.

All5 affected native rotation/layout tests passed in CurrentRotationChecks.xcresult using the current clean-store/localized fixtures: paused launch rotation, all modes/every rotation, completion, paused time/round preservation, and largest accessibility subtitle. Existing assertions remain intact; only the previously proven bounded viewport-settling helper is shared. Strict format/lint and all48 Python tests passed.

The current85-test portable suite initially exposed a stale embedded resource bundle: the compiled package resource product contained Spanish strings, but an older embedded test-product copy contained only the three sounds. A fresh `.build/PortableValidation` build passed all85 tests. Moving only the stale generated macOS test product aside (retained as stale-portable-test-bundle.xctest in task storage) forced a correct resource embed; the ordinary `swift test -Xswiftc -warnings-as-errors` then also passed all85. No localization/test behavior was changed or skipped. Logs: portable-clean.log and portable-default-rebuilt.log.

Earlier long UI attempts were interrupted or hit simulator preflight/idle-service failures and are not passing evidence. Remaining full native/Cloud and actual Duo matrix checks must run serially, on an exact source revision. The newer feature commits also extend the test inventory; use a bounded larger overall runner allowance when executing the full expanded suite.
