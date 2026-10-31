# Local distribution verification interrupted by simulator shutdown

Result: `.build/LocalDistributionVerification/.build/Results/FitnessTimer-20261031T195330Z.xcresult`;146passed,1failed,0skipped. The failed case is `LanguageLayoutTests.testGermanStaysReachableAtAccessibilityTextSizes`, reported as a test crash with signal term. The original failure remains recorded; later test-session recovery does not make the complete gate successful.

Diagnostics exported read-only to `.build/cloud-distribution/local-distribution-crash-diagnostics/`. Filtered simulator shutdown evidence: `.build/cloud-distribution/local-distribution-shutdown-simulator.log`.

## Direct timeline

-15:55:17.831: German accessibility case starts. AppPID48069 launches; runnerPID47000 waits for initial mode.rest AX query. No product assertion fails.
-15:55:26.819: simulator launchd_simPID46494 logs `System shutdown initiated by kernel - launchd got a SIGTERM`, commits system shutdown and traverses its shutdown state machine.
-15:55:27.312: simulator testmanagerd receives SIGTERM; unrelated simulator services also receive SIGTERM.
-15:55:28.301: testmanagerd closes two harness sessions while shutting down.
-15:55:30.235: xcodebuild loses connection to test process.
-15:55:30.354: xcodebuild records signal15 death notices for runner47000 and app48069. The simulator894E336E-FE47-4722-BE24-B6586E330AAC becomes Shutdown.
-15:57:30.895: crash-report synchronization times out after120seconds waiting for simulator boot, reporting state1(Shutdown).
-15:57:51.894:20-second fallback collection finishes and reports the failed test. The runner subsequently restarts for remaining tests.

The first UI diagnostic `Session-FitnessTimerUITests-2026-10-31_155357-gSIPSB.log` contains the UI-query/death sequence around lines74260 onward and the crash-reporter fallback at its end. No FitnessTimer IPS crash report exists in the export.

## Conclusion and limits

This failure was caused by a whole-simulator lifecycle interruption during the test, not a demonstrated app-specific crash. The test had run only approximately9seconds when simulator shutdown began; the600-second test and1800-second runner limits did not expire. The kernel-generated signal log does not identify the original requesting process or human action; do not infer a caller. A narrowly filtered host CoreSimulator/Simulator/simctl unified-log query yielded no additional records.

A full host process inventory also exceeded a four-second read-only bound while targeted process queries completed; that symptom alone does not establish the shutdown's cause. No app, simulator, runner or service state was changed by this investigator.

## Next verification

Run the unchanged failed German accessibility case on an exclusively owned destination, then rerun the complete required gate. Preserve assertions, configured bounds and this failed result. If shutdown repeats, collect host CoreSimulator lifecycle logs concurrently and identify the shutdown requester before changing app code.

Primary Apple references consulted: [SIGTERM](https://developer.apple.com/documentation/xcode/sigterm), [common crash causes](https://developer.apple.com/documentation/xcode/identifying-the-cause-of-common-crashes), [execution time allowance](https://developer.apple.com/documentation/xctest/xctestcase/executiontimeallowance), and [understanding hangs](https://developer.apple.com/documentation/xcode/understanding-hangs-in-your-app). Software termination, watchdog termination and app main-thread unresponsiveness are distinct mechanisms; the collected lifecycle logs establish the first here.
