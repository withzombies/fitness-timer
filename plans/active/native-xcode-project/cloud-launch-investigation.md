# Cloud UI launch investigation

## Result

Do not change AMRAP logic or weaken its test. The failing operation is the first UI test's synchronous `XCUIApplication.launch()` at `FitnessTimerUITests/LaunchTests.swift:102`, before selecting AMRAP or starting the timer. Exported XCTest diagnostics show that the runner requests a background assertion for the already exited unit-test host PID while a different app process has successfully launched. This establishes the observed launch failure mechanism; the origin of XCTest's stale process selection is not proven.

## Reproduction and evidence

Source: `193600f86174a876831db6335d58cae1668aa93e`, Xcode 27.2 RC / iOS 27.2 (24B114).

- Phone Default 13: only iPad mini (6th generation) fails `LaunchTests.testAmrapRoundControls()`; its seven other destinations pass that case. The remaining 54 test entries succeed.
- Internal 12: only iPhone 16 Pro fails that same initial launch; seven other destinations pass it. The remaining 54 entries succeed.
- The failing devices differ, and iPad mini passes in Internal 12 while iPhone 16 Pro passes in Default 13. Thus the available evidence does not support a deterministic device-layout defect.
- Watch Default 11 passes all 52 test entries, including WatchWorkoutTests.

The downloaded failed xcresults were exported with `xcrun xcresulttool export diagnostics`. Raw artifacts remain ignored under `.build/cloud-distribution/artifacts/`; exported diagnostics are under `.build/cloud-distribution/launch-research/{default13-diagnostics,internal12-diagnostics}/`.

### Default 13 chronology (Cloud host local time)

1. Unit-test session launches FitnessTimer PID 3312 at 08:31:25.642.
2. All 44 hosted unit tests pass; PID 3312 exits normally, code 0, at 08:31:30.189. Xcode removes it from SimulatorSessionMap.
3. First UI test calls `app.launch()`. Xcode launches the new FitnessTimer PID 3383 at 08:31:37.512 and confirms launch completion.
4. The UI runner nevertheless sets its launch token against `dev.aquilon.fitnesstimer (pid:3312)` at 08:31:37.671, then requests that dead process's background assertion at 08:31:37.675.
5. Assertion reply is `acquired: NO` at 08:31:37.679. XCTest reports error domain `com.apple.dt.xctest.ui-testing.error`, code 0, with no underlying failure details.
6. The next UI test terminates the live PID 3383 and launches successfully. The application launch assertion—not an AMRAP expectation—failed.

### Internal 12 chronology

The same mechanism repeats: hosted unit process PID 4227 exits normally at 08:31:45.005, then the first UI launch requests its background assertion at 08:31:54.768. This independently confirms the stale unit-host PID pattern.

Neither exported diagnostic tree contains a `FitnessTimer*.ips` crash report. Numerous Apple simulator-service crash reports exist, but no causal relation to this failure has been established; do not claim one. Runner-backgrounding initialization itself succeeds in Default 13, so this differs from the Appium direct-launch problem below.

## Next action

1. Preserve these failed runs and diagnostics. Rerun the complete failed iOS Cloud action once with unchanged test code and destinations. Treat this as a diagnostic experiment, not a silent retry policy or proof that a product bug was fixed.
2. If it passes, record the original failures and subsequent successful run separately; report the observed XCTest process-handoff problem honestly.
3. If the same stale PID failure recurs, reproduce the hosted-unit-to-UI transition with fixed test repetitions and collect launch/session diagnostics on the failing runtime. A possible experiment is explicit app termination plus a bounded `.notRunning` state check before the initial UI launch; this is only a hypothesis, not yet an implemented or verified fix. Test it against the existing failure before committing.
4. Do not add app background entitlements, audio workarounds, arbitrary sleeps, `XCTSkip`, `XCTExpectFailure`, app-launch retry loops, or automatic retry-until-green. None addresses the proven stale PID mechanism, and several would hide the failure.

## Inspected implementations and primary research

Read the complete local `LaunchTests.swift` and app entry point, plus corresponding launch/setup patterns in `PoseLayoutTests.swift` and `WatchWorkoutTests.swift`. All use the native synchronous `XCUIApplication.launch()` contract; the app's launch path creates a local session and does not activate audio or request background runtime.

Primary sources searched and read:

- [Apple XCUIApplication.launch()](https://developer.apple.com/documentation/xcuiautomation/xcuiapplication/launch()) — launch is synchronous, reports launch-sequence failures as test failures, and promises to terminate an already running instance. Full Markdown retrieved to ignored research storage.
- [Apple: Running tests and interpreting results](https://developer.apple.com/documentation/xcode/running-tests-and-interpreting-results) — use test reports' installation/launch/test logs and fixed repetitions to investigate reliability. Full Markdown read.
- [Apple WWDC21: Diagnose unreliable code with test repetitions](https://developer.apple.com/videos/play/wwdc2021/10296/) — fixed repetitions and until-failure support diagnosis; retries can conceal product defects, so do not use a permanent retry policy as the fix. Transcript read.
- [Apple WWDC22: Author fast and reliable tests for Xcode Cloud](https://developer.apple.com/videos/play/wwdc2022/110361/) — fresh Cloud simulators expose setup assumptions; prepare state explicitly and diagnose time-dependent failures. Relevant reliability and test-plan transcript read.
- [Element X maintainer-owned failed CI run](https://github.com/element-hq/element-x-ios/actions/runs/26802671352) — another app reports the same background-assertion error in its launch wrapper. This is evidence that the message is not Fitness Timer-specific; it does not establish our underlying cause or a validated workaround.
- [Appium maintainer-owned issue #22636](https://github.com/appium/appium/issues/22636) — a different Xcode 27 runner-backgrounding problem uses a direct devicectl launch path and code 10300. Our runner's own background assertion succeeds and the failure is against the target app's dead unit-host PID, so this issue is not an exact match and must not be cited as proof of an identical known Apple bug.

No source files, test plans, workflow settings, or app behavior were modified by this investigation.
