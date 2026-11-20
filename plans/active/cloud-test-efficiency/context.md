# Context

## Cloud evidence

Build 126 (`f720e80b-1791-4588-8db5-b191f7aa2f32`) uses commit `62b03f1`; its iOS action is `ed6dc499-85de-499a-858b-08e01ff638ec`. It started November 20 at 14:48:54 UTC. Build, Archive and watchOS tests succeeded. The iOS action reported 31 issue records while test/crash artifacts were still being collected.

Private API snapshots, logs, crash bundles and result bundles live in `.build/cloud-test-audit/`. The 31 messages and observed failures are recorded in [failures.md](failures.md). Across retained API snapshots, 17 test functions failed in 24 destination/test runs; eight devices were scheduled, seven returned results at the initial read, and later incomplete snapshots omitted some previously reported devices. Retain all observed failures rather than treating an incomplete snapshot as a clean result.

Cloud uses Xcode 27.2 final (27B52), while the installed local toolchain is 27.2 RC (27B48). Local success does not establish Cloud success.

## Study

Searched Apple documentation and read the relevant public guides before changing code or configuration:

- https://developer.apple.com/documentation/xcode/configuring-your-xcode-cloud-workflow-s-actions — Fruta examples; Test builds its own products; more destinations increase runtime; separate frequent and extensive verification.
- https://developer.apple.com/documentation/xcode/running-tests-and-interpreting-results — targeted, repeated and complete test runs; diagnosing result bundles.
- https://help.apple.com/xcode/mac/current/en.lproj/devc234b1bc4.html — complete test-plan configuration guide.
- https://developer.apple.com/documentation/swiftui/composing-custom-layouts-with-swiftui — custom layout implementation; also studied ProposedViewSize and LayoutSubview.sizeThatFits references for the mode picker.
- https://developer.apple.com/videos/play/wwdc2022/110361/ — Food Truck examples for deterministic dependencies, independent parallel tests and efficient Cloud verification.
- Apple’s List container, XCUIElement.exists and isHittable documentation — lazy rows may not be present in the accessibility hierarchy until scrolling reveals them.

No unavailable proprietary implementation was reviewed.

## Confirmed fixes

1. **iPad mode hit targets.** Clear backgrounds allowed unselected plain buttons to expose only the label width; selected EMOM exposed its full segment. Added a rectangular content shape to the full label in `WorkoutSetupView.swift`. Existing strict French/Russian width assertions reproduced the Cloud failures on iPad, then passed unchanged on iPad and iPhone. Evidence: `LabelRed.xcresult`, `LabelGreenIPad.xcresult`, `LabelGreenPhone.xcresult` under the audit directory.
2. **Workouts finishing during control checks.** Cloud queries took 190–286 seconds while accelerated workouts lasted about 27–60 real seconds. Error hierarchies show completion controls instead of running controls. Single-workout lifecycle, round-count and long-preset checks now use the existing injected frozen clock at four seconds. Rest recovery, foreground and completion tests keep advancing clocks. Seven targeted tests passed in `.build/CloudTimingAuditResults.xcresult`.
3. **Help scrolling on a small phone.** The exact Cloud SE recording shows Privacy below the viewport, repeated `exists == false` queries, and no swipes before the 15-second failure. `reach` incorrectly waited for a lazy List row before scrolling. It now performs bounded scrolling with guarded existence/frame/hittability checks, then retains frame settlement and final reachability assertions. It stops scanning once reachable. All three Help tests and the accessibility Preset test passed on a fresh SE 3 simulator; the green trace shows missing row → swipe → row appears → URL assertion passes. Evidence: `.build/CloudSEHelpResults.xcresult` and `.build/cloud-se-help-green-activities.json`.

No assertions, test functions or test-plan coverage were removed or disabled.

## Remaining simulator uncertainty

Downloaded crash bundles contain 61 KonaSynthesizer missing-AudioToolbox/dyld reports, 29 AppIntentsLiveEntityService traps, 29 intelligencetasksd crashes and watchdogs in WidgetRenderer and other Apple services. No FIT TMR or test-runner crash report was present in those downloaded bundles. This supports simulator instability but does not prove the cause of every missing-process, background-assertion, phase or query timeout.

The first full local iOS run had one AMRAP idleness failure after a 60-second event-loop wait. Subsequent round-count assertions passed; its spindump had no samples. Three isolated repetitions passed unchanged, followed by a complete two-worker run with 276 passing tests and no runtime warnings. No production clock race was demonstrated or patched.

## Saved workflow configuration

All enabled phone workflows use one iPhone SE (3rd generation), one iPad Air 11-inch (M3), and one Apple Watch Series 12 (42mm), with matching 27.2 runtimes. The compact phone retains the boundary case that exposed the Help regression; local full verification also covers a standard iPhone 16. Moving from eight iOS destinations to two removes 75% of repeated iOS executions, without promising an equivalent wall-time reduction.

- External TestFlight (`7c32d286-8eb3-4500-8ee6-087ab246af9f`) automatically starts for every branch push and tag; newer branch pushes cancel older branch-triggered runs. Manual branch/tag starts remain. The archive is App Store eligible and existing Internal/External Testers post-actions remain.
- Both standalone Internal TestFlight workflows are disabled: phone `AF2465EB-0763-4FCC-862C-47F036DB91A6`, watch `1894665A-C690-4BDF-AF09-EF8FEB046C0F`.
- Both Default workflows are manual-only: phone `8214A7F2-0C96-4284-B506-E3186B4FEB10`, watch `2A99C532-B4C1-4854-A06C-F45BEBFAFA81`. Redundant standalone Build actions were removed; required native tests remain.
- App Store Release (`de17d97c-861e-4bfb-a4cb-8223dad0baa6`) retains its existing release-tag flow, with the reduced matrix. No existing build was submitted for App Review.
- Watch workflows had invalid/null Xcode/macOS references and rejected edits. They now use the supported Latest Release environment, matching the phone.

Destination edits for delivery workflows were saved through App Store Connect because public API action replacement rejected their deployment linkage. Trigger/enabled-state edits used the API. Start-condition updates replace the entire condition set, so intended branch/tag/manual conditions were explicitly preserved and read back. Final snapshots are `.build/cloud-test-audit/<workflow-id>-final.json`.

## Verification and resume point

- Fresh `Scripts/check_sources.sh` passed after the source edits: SwiftFormat, strict SwiftLint, 123 Python tests and 206 portable Swift tests.
- Both native schemes built Release and Debug test products without compiler warnings in `.build/Results/Verification-20261120T152241Z-b6uigb/`.
- Full watchOS suite: 213 tests passed (275 parameter-expanded runs), no failures or skips. Existing AudioCuePlayerTests runtime warning remains; no compiler/linter warnings.
- Full iOS run before the later scrolling change: 276 tests passed (346 expanded runs), no failures, skips or runtime warnings, in `.build/cloud-test-audit/PhoneRerun.xcresult`.
- Targeted SE checks with the scrolling change: four tests passed, no failures, skips or runtime warnings.
- **Pending:** final complete iOS run after the scrolling change, three workers and no concurrent native jobs. Log `.build/cloud-final-ios.log`; result `.build/cloud-test-audit/FinalPhone.xcresult`.
- Preserve the pre-existing edits to both xcstrings catalogs and unrelated untracked review/TestFlight files. Commit only this task’s files after verification. Push the fixes to activate the new automatic external workflow, then inspect that exact Cloud revision. Local green and saved workflow settings do not establish a successful Cloud run or external delivery.

## Resume after interruption

The user interrupted the final three-worker iOS run. Its log ends with BUILD INTERRUPTED and its result bundle has no Info.plist. One rotation failure line appears just before interruption, but the incomplete artifact provides no failure detail; do not treat it as a successful or diagnosable completed run. All source files were already built successfully. Restarted the full unchanged iOS suite with two workers, which previously passed: `.build/cloud-final-ios-resumed.log`, `.build/cloud-test-audit/FinalPhoneResumed.xcresult`. Keep the interrupted artifact for provenance; it is not verification evidence.

## Completed Cloud 126 report

After resuming the task, build 126 had finished at 16:10:08 UTC with ERRORED status (about 81 minutes). Its complete report now has 52 test-failure issue records, 24 failing test functions and 34 failing destination/test runs, with all eight devices reported. The earlier 31-record view was incomplete. Updated failures.md to the complete authoritative result; retained earlier snapshots for provenance. New symptoms include wheel controls/values, a toolbar-position assertion and delayed/missing phase or Help text. They are identified but not claimed fixed without reproduction or a fresh Cloud result.

## Final local result

The resumed complete iOS run exited 0: 276 tests (346 parameter-expanded runs), no failures or skips. Evidence: `.build/cloud-test-audit/FinalPhoneResumed.xcresult` and `.build/cloud-final-ios-resumed.log`. It includes the scrolling-helper change. The existing AudioCuePlayerTests runtime warning is present, as on Watch; no compiler/linter warnings. Together with the completed Watch run (213 tests), Debug/Release builds, fresh source checks, targeted iPad label tests and SE Help tests, the scoped changes satisfy the local verification gates. The interrupted run remains excluded from pass evidence.

The source and documentation are ready to integrate. The task remains active for the next Cloud run and unresolved simulator-specific failures. Live workflow configuration has already been saved and read back; delivery and test success must be verified on the exact pushed revision. Subsequent operational API responses are retained in ignored `.build/cloud-test-audit/` to avoid a documentation-only push triggering a duplicate delivery build.

## Build 127 follow-up

Automatic External TestFlight build 127 (`370ed630-05f8-4059-acb6-732b9425cc8e`) uses pushed commit `1ce9a29`. Archive and Watch tests succeeded; delivery post-actions were skipped while iOS reported failures. Initial results: EMOM rotation (158.9 s), pose layout (149.0 s), and German mode layout (236.7 s) on SE 3; Intervals lifecycle minute-wheel helper failure (55.1 s) on iPad Air M3. Evidence in `.build/cloud-127/`. The iPad artifact shows the minute wheel already at the requested 1; the 5-second two-sample settlement check appears unable to obtain two expensive snapshots within its deadline. Investigating exact activity/recording evidence before the fix. Remaining layout failures require SE artifacts before assuming the same cause.

### Build 127 confirmed wheel fix

All three Cloud failure snapshots show minute 1 correctly selected. The recording header shows 1:28 while the second wheel is still coasting toward 00. Each accessibility query takes about four seconds, so the five-second read-only settling check often obtains only one sample and falsely rejects the correct minute value. Changed only that budget to 15 seconds; retained two consecutive matching reads, exact target assertions and the existing three-adjustment limit. No production picker change. Studied Apple's adjust(toPickerWheelValue:), Picker and wheel-style references before editing.

Targeted iPad validation: all four DurationWheelTests plus IntervalsLifecycleTests passed (five tests, zero failures/skips/runtime/compiler/linter diagnostics), `.build/Cloud127WheelResults.xcresult` and `.build/cloud-127-wheel.log`. Fresh shared source gates also passed; the full unchanged iOS suite is now running on SE 3 with two workers in `.build/cloud-127/FullSE.xcresult`, log `.build/cloud-127-full-se.log`. No concurrent native jobs.

SE artifact handling: Cloud has reported all 276 SE results (273 pass, three fail), but its detailed result bundle is still uploading. An investigator polls at most once per minute for at most 15 minutes. SE logs became available and confirm the test names, but lack the per-step cause. No speculative layout fix has been made; German already uses a real clock, and a one-shot frozen clock would break repeated workouts if reused blindly.

### Local SE simulator-state diagnosis

The first full SE run completed with 51 UI passes, one Preset accessibility failure and a unit-host connection failure, so it is not a passing verification. All three Cloud SE failures passed unchanged locally. Diagnostics show both local failures share a stale Live Activity copied from the reused base simulator: liveactivitiesd background-launches the app to end that activity during reinstall, just before XCTest requests its configured launch. Both launches reuse the same process. The unit process lacks test injection; the preset process lacks requested launch arguments. Evidence: `.build/cloud-127/full-se-unit-launch-system.log` and `full-se-preset-launch-system.log`. No app or test-helper parser change is justified.

Stopped the not-yet-started unit-only retry (exit75, excluded from verification), then created fresh disposable SE `23C82E93-DE0D-404C-8035-1D744CD63319` without inherited app/Live Activity data. Full unchanged suite rerunning with two workers: `.build/cloud-127/CleanSE.xcresult`, `.build/cloud-127-clean-se.log`.

Study references for the wheel settlement change (Apple primary documentation, reviewed before editing):
- https://developer.apple.com/documentation/xcuiautomation/xcuielement/adjust(topickerwheelvalue:)
- https://developer.apple.com/documentation/swiftui/picker
- https://developer.apple.com/documentation/swiftui/pickerstyle/wheel

The bounded 15-minute SE artifact watch ended with no detailed SE bundle. Apple listings intermittently omit the already-downloaded SE log, and alternate supported page limits return the same incomplete listing. Browser fallback is unavailable: CUA reports `cgWindowNotFound` for Safari and the browser host unavailable. Cloud cause remains unresolved, rather than inferred from long durations alone.

### Follow-up verification ready to integrate

Fresh clean-SE full suite exited0: 276 tests /346 expanded runs, zero failures/skips/runtime warnings. Artifact `.build/cloud-127/CleanSE.xcresult`; log `.build/cloud-127-clean-se.log`. The unchanged three Cloud SE failures all passed. Alongside five targeted iPad passes, fresh format/strict-lint/Python/portable-Swift checks and the successful Debug test build, this verifies the sole test-helper change. Existing complete Watch and Release evidence from the parent commit remains applicable because no production or Watch source changed. No compiler/linter warnings were reported.

Commit only DurationWheelTests.swift and this task's documentation, preserving both pre-existing resource-catalog edits and unrelated untracked files. Push this focused correction to trigger External TestFlight. The three Cloud SE failure causes remain unresolved pending Apple's detailed bundle; neither local success nor the picker fix proves them resolved.

## Build 128 local fixes requested

User explicitly requests fixing locally. Exact run128 (`4d7f8592-0a11-4129-9420-32133884865f`, cb062b3) reports three functions/four destination failures: IntervalsLifecycle SE query timeout at LaunchTests.swift82; Spanish accessibility SE Pause not reachable; Russian accessibility SE and iPad Pause not reachable at LanguageLayoutTests.swift84. iPad Intervals now passes. Archive/Watch pass; detailed iOS result bundles initially missing. Starting unchanged targeted three-iteration local SE reproduction on a fresh disposable base C088DE53-4228-4595-9B33-50F6429A0A7D to avoid inherited Live Activity launch collisions. Investigators inspect exact Cloud evidence/code while parent owns native runs.

### Accessibility RED and cause

Cloud128 exact activities/recordings establish three failing assertions with active workouts still running: Spanish SE and Russian iPad in AMRAP, Russian SE in Intervals. After each failing START, reach emits zero upward swipes and eight downward swipes. Its initial upward-loop check sees Pause as hittable, but the changing layout moves Pause below the viewport before its downward-loop check. Spanish video frames place the successful hit sample around early active layout, so the exact first sample cannot be assigned to preparation. It then scrolls away from the control. Final frames retain the active workout, ruling out timer completion. Evidence `.build/cloud-128/{se-Spanish,se-Russian,ipad-Russian}AccessibilityLayoutTests-activities.json` and exported recording frames.

Minimal correction adds an explicit Work-phase assertion immediately after START in exerciseAccessibilitySizes, before querying/scanning active controls. This preserves all existing checks and strengthens the intended active-layout precondition; exerciseModes retains separate lead-in coverage. No production layout change. Cloud failures are RED evidence; unchanged repeated local checks additionally establish baseline timing.

Primary references searched and read completely before editing: Apple's XCUIElement isHittable (offscreen/covered distinction), waitForExistence(timeout:) (existence only), and swipeUp() (gesture operation):
- https://developer.apple.com/documentation/xcuiautomation/xcuielement/ishittable
- https://developer.apple.com/documentation/xcuiautomation/xcuielement/waitforexistence(timeout:)
- https://developer.apple.com/documentation/xcuiautomation/xcuielement/swipeup()

The correction also replaces the two one-way reach loops with one bounded 12-gesture loop that re-evaluates the current target position for every gesture. Absent/empty lazy rows retain the four-up/eight-down fallback; the settling wait and final reachability assertion remain. This addresses the proven wrong-direction scan without assuming one phase assertion eliminates every geometry change.

Unchanged targeted SE baseline finished successfully: three iterations each of Spanish/Russian accessibility and Intervals lifecycle (nine runs), `.build/cloud-128-local-red-se.xcresult`. These passes do not negate Cloud RED or claim local reproduction of the infrastructure-sensitive timeout.

### Intervals main-thread blockage

Exact Cloud SE spindump `IntervalsAttachments/0E7DD676-7EA1-4E94-BCA9-F5D7AB3FEDA0.txt` shows all 101 main-thread samples blocked for over 60seconds in WorkoutSetupView.startButton -> TimerSession.start -> WorkoutKeepAlive.begin -> HealthWorkoutSession.start -> synchronous HealthKit IPC waiting on healthd. Fix startup/end work by actor isolation plus asynchronous lifecycle coordination; add tests for reset while startup is pending and restart ordering. Preserve held audio, short background bridge, no-workout-builder policy and complete strict concurrency.

### Deterministic test steering

User wants reliable tests rather than recurring timing failures. Accessibility layout now launches a fresh app/frozen elapsed4 clock per mode. It still asserts the active Work phase and reachable controls, but workout progression cannot expire/change phases while slow queries scroll. Timed transition tests retain advancing clocks. The stronger current-frame scan avoids repeated frame snapshots within each attempt.

Health startup/cleanup primary sources studied before editing:
- https://developer.apple.com/documentation/healthkit/hkhealthstore/authorizationstatus(for:)
- https://developer.apple.com/documentation/healthkit/hkworkoutsession/init(healthstore:configuration:)
- https://developer.apple.com/documentation/dispatch/dispatchqueue

Health lifecycle regression RED: deliberately dropping a late startup end handler produces [start,start] rather than [start,end,start], one failing test in `.build/Cloud128HealthLateResetRedActual.xcresult`. Correct implementation restored, then all seven tests passed with zero failures/skips/runtime warnings in `.build/Cloud128HealthFinal.xcresult`. They cover audio release during suspended startup and ordering both pending startup and established asynchronous teardown. An earlier incorrectly filtered mutation command selected zero tests and is excluded from evidence.

Fresh source gates pass: format, strict lint,123 Python and206 portable Swift. Targeted native UI validation is running3iterations on fresh SE and iPad Air M3 (`.build/Cloud128UIGreen.xcresult`), followed by full local verification. No remote workflow changes or new Cloud run are needed for the user's local-fix request.

User's latest steering authorizes reducing automatic Cloud coverage, beyond earlier destination-only reduction. Added dedicated FitnessTimerCloud/FitnessTimerWatchCloud schemes and corresponding CloudSmoke plans, selecting20explicit existing nonparameterized tests (14phone,6Watch, including all7keepalive tests and twoUIchecks). Full local/manual plans unchanged. Baseline automatic matrix765test/device executions becomes20(97.4% fewer), conditional on liveworkflowupdate toonephone+oneWatch. Newplan per-test cap120seconds versus fullplan600. StaticJSON/XML/methodexistence checks and123Python tests passed. Native execution/count verification remains. AppStoreConnect browser sign-in requires Apple2FA fromuser; API authentication works, but delivery-action updates previously reject round-tripping publicAPI's incomplete deploymentbinding.

Primary sources searched/read completely before smoke configuration:
- https://developer.apple.com/documentation/xcode/configuring-your-xcode-cloud-workflow-s-actions
- https://developer.apple.com/documentation/xcode/running-tests-and-interpreting-results
- https://help.apple.com/xcode/mac/current/en.lproj/devc234b1bc4.html

The phone Cloud scheme supplies the existing skipBackgroundAccessPrompt/inMemoryWorkoutStore/muteCueAudio launch flags to its unit-test host, avoiding permission UI and real storage during core unit discovery/execution. UI smoke continues to launch through localized(). Studied Apple's scheme arguments guide and unit-test startup guidance (WWDC18 Testing Tips & Tricks); Apple's DTS confirms scheme/test-plan arguments target the runner, while XCUIApplication launches need their own arguments. This uses existing production LaunchOptions rather than adding test-only app code. Native smoke validation must confirm the host receives those flags.

Full verification first attempt encountered an abnormal simulator launch/exit state: Japanese mode.amrap becomes missing after a fresh launch with no mainwindow, then the next test cannot terminate the same PID60245. Process status E(tryingtoexit), zeroRSS/VSZ and no inspectablethreads; no appstack can justify anotherproductionpatch. Preset landscape also timesout but spindumps containonly 'No samples'. Actor authorization completed on abackgroundthread in18ms, confirming the original HealthKit fix executed. Both platform jobs were interrupted(exit75) and the failed/incomplete run is excluded from pass evidence. Restart verification sequentially after shutting down only task-created simulators.

Also isolate the normal phone scheme's unit-test host with the same existing launchflags asCloud: skip permission prompt, memory store and muted cues. Its actual prior host logs show a Health authorization query before unit tests begin, so permission UI/backendstartup is irrelevant nondeterminism. Fulltest selections and interactiveRun settings remain unchanged.

Correction: test-plan-selected actions ignore the scheme's launch-argument entries in generated runners. Build metadata exposed an empty argument list, so those scheme edits were removed and commandLineArgumentEntries were added to the normal phone plan and phoneCloudSmoke plan instead. Fresh Cloud build-for-testing succeeds and generated runner now includes all3flags, with13unit+1UI OnlyTestIdentifiers. Small Cloud targets now run serially: parallelizing a few subsecondunit tests only adds simulator clones/startup overhead. Native20test execution validation is next. The not-yet-executing sequential full attempt was interrupted(exit73) while correcting runner configuration and is excluded from pass evidence.

Source-controlled delivery fallback implemented: configure_cloud_tests.py runs after sourcechecks, only for exact External TestFlight/App Store Release workflow names. It stages smoke targets/options into standard plans in CI's temporary checkout, retaining configuration identity and upstream plan names. Manual/local full-plan files remain full. Four real-file subprocess tests exercised RED(absent script/hook) then GREEN; all127Python tests pass. Bothinputs loadbeforewrite, so malformedwatchinput leavesbothfullplans untouched. Currentmatrix34native executions(95.6%cut); iPad-removal pendingApple2FA reduces to20(97.4%cut).
Primary sources read before hook implementation: Apple's environment-variable reference(CI_WORKFLOW), custom-build-script guide(postclone peraction/temporarycheckout), workflow-actions guide(sourcebuild-for-testing vs source-free execution).

Local simulator service was restarted after zero-app launch stalls persisted across attempts. Tiny suite still waitsbeforehostprocesscreation; DevToolsSecurity reportsdisabled, and a SecurityAgent process appeared alongside debugserver aroundthe firstfullrunfailure. Computercontrol is blocked from accessing SecurityAgent, so user was asked to check/complete any DeveloperToolsAccess prompt. This is a diagnostic lead, not a proven newappcodecause. Apple2FA also remains pending for destination editing. No security settings were changed.

## Current resume point

All changes remain local/uncommitted. Do NOT include pre-existing InfoPlist/Localizable catalog changes or unrelated untracked review/TestFlight files in a commit. Native full verification is NOT passing: firstfullrun interruptedafterlaunch/exit failures, sequentialattemptinterrupted while correcting runnerflags, two tiny-suite attempts couldnotlaunchhost and lastboundedattempt timedout600seconds(exit124) evenafterSimulatorServicerestart. No ongoingnative testjob remains. No security settings changed. SecurityAgent/debugserver authorization is a diagnostic lead; userinputpending toinspectprotectedDeveloperToolsAccess prompt. OriginalApple2FA prompt also pending; onlyremovingextra iPad needsportal now.

Fresh finalsource gates exit0: formatting/strictlint,127Python tests,206portableSwift. Actualearlierfocusednativechecks:7lifecycle tests and18UIruns passed(no failures/skips/runtimewarnings); no sourceSwiftchangesafter those excepttestplanhostconfiguration. Debug/Releasebuilds bothplatforms passedbefore runtimebreakdown. FinalCloudscheme build-for-testing succeedsforphoneandWatch. Generatedmetadata confirms13phoneunit+1UI,5Watchunit+1UI; noParallelizationEnabledtrue, unitInProcessParallelizationEnabledfalse;120secondlimits. Phonehostargsincludeall3isolationflags. These metadata/build results are NOT nativeexecutionpasses.

Pending: resolveMac test-host launch/authorization blocker, execute20smoketests and finishfulllocalgates; then commit/pushscopedchanges so postclone selectionactuallyaffectsCloud. Do not claim live34/20tests untilnextpushedCloudrevisionlogsselection. Futuredeliveryhookstages14per iOSdest+6Watch (34withexistingiPad,20afterremoval); fullmanual/localselection remainsunchanged.

## Authorization resumed

User completed the requested authorization. Native launch now works: `.build/CloudSmokeIOSAuthorized.xcresult` finishes in11.5seconds with oneUItest passing. This exposed a smoke-selection bug: configured13SwiftTesting identifiers executedzero unit tests. Do NOT count this as14passes. Investigating canonical SwiftTesting plan selectors; actualexecution counts are required. Fullnormal iOS suite rerunning afterauthorization in `.build/Cloud128FullIOSAuthorized.xcresult` / `.build/cloud-128-full-ios-authorized.log` with2workers and its fullselection retained. Newrunpresetlandscapepasses16seconds versusprevious179secondtimeout. DevToolsSecurity disabledstatus alone doesnotproveauthorizationfailure; no globaldeveloper/securitymode changed.

Canonical smoke selection fixed: Xcode-generated Swift Testing plans use selectedTests.suites[].testFunctions, not XCTest stringarrays. Actualfixed phone run `.build/CloudSmokeIOSSelectionFixed.xcresult` passes14tests/0fail/0skip in11.1seconds, including13Swift tests. Guard now rejects legacyunit arrays, empty/malformed/duplicate selections and incorrect14/6 totals before anyplanwrite. All130Python tests pass.

PostauthorizationfullWatchpasses213tests/275expandedruns withzero failures/skips/runtimewarnings: `.build/Cloud128FullWatchAuthorized.xcresult`. FulliOSfirst completed279tests with278pass/1fail, zero skips/runtimewarnings. PausedRotation EMOM recording final frame `.build/cloud-128-paused-lastframe.png` shows10:00complete:60seconds beforeResume and60seconds after waiting forXCTestanimations lets10x clockfinishworkout. MissingPause iscorrectappbehavior. OnlyPausedRotation testnowusesonefreshfrozenelapsed4apppermode; allstate/time/round/rotation/resume/reset assertions retained. Focused3repetitionsinprogress, thencompleteiOSgate again. FullWatchsourceunchanged, passed evidence retained.

Final focusedpaused-rotationGREEN:3consecutivepasses(63.2,59.7,59.2seconds), `.build/Cloud128PausedRotationGreen.xcresult`, no failures/skips. FulliOSfinalrerun now `.build/Cloud128FullIOSFinal.xcresult` / `.build/cloud-128-full-ios-final.log`. AllotherWatch/Swift/Appsource unchanged since theirsuccessfulgates.
ActualCloudsmokeexecutionverified: phone14/14 `.build/CloudSmokeIOSSelectionFixed.xcresult`, Watch6/6 `.build/CloudSmokeWatchSelectionFixed.xcresult`, zero failed/skipped/runtimewarnings. Watchfull213/275expandedpass preserved. Finalsourcegatepassafterallcodeedits: format/strictlint,130Python,206portableSwift. Browsercontroltimedout whencheckingdestinationediting; source-controlled34execution fallback doesnotrequirethatportaledit. No newauthorizationrequested.

## Verified integration

FinalfulliOSrunexit0:279tests/349expanded, no failures/skips/runtimewarnings, `.build/Cloud128FullIOSFinal.xcresult`. FullWatchexit0:213tests/275expanded, no failures/skips/runtimewarnings, `.build/Cloud128FullWatchAuthorized.xcresult`. Also18targetedSE/iPadUIruns,3pausedrotationrepetitions andactual14+6smoketests passed. Finalsourcegates130Python/206portableSwift plusformat/strictlintpass. Debug/Releasebothnativeplatformbuilds pass; no compiler/linterwarnings. Interrupted/zero-selection/timed-out runs remain excluded.

App/testfixes committed76b0c22: HealthKit startup and cleanupactor, orderedasynckeepalive,7lifecycletests, stablelayout/rotationclocks, adaptiveUIreaching andisolatedphoneunithost. NextcommitcontainsCloudconfiguration/hookanddocs; pushboth together toavoid anintermediatefullCloudmatrix. Preserveunrelateddirtycatalogs/untrackedreviewfiles. Currentliveworkflowdestinationreadbackconfirms2iOS+1Watch andexactworkflow namesmatchinghelper; sourcehookthereforereduces765to34nativeexecutions onnextdeliveryrevision. Preferred20requiresoptionalportaliPadremoval, which remainsblockedbybrowsercontroltimeout.
