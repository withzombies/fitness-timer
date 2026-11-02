# Context
Research read during planning: Apple Design and build apps for watchOS 10 (https://developer.apple.com/videos/play/wwdc2023/10138/), Update your app for watchOS 10 (https://developer.apple.com/videos/play/wwdc2023/10031/), Meet Apple Watch Series 7 (https://developer.apple.com/videos/play/tech-talks/10884/). Reviewed full public walkthroughs: native hierarchy/inline titles; vertical tabs and last-page scrolling; system margins/buttons. No proprietary source reviewed.
Baseline: lint/format, 3 Python tests, 37 portable tests, 39 native unit tests per platform, 6 iOS and 3 watch UI tests pass. Existing 40mm interval smoke test passes but does not assert individual adjustments.
Existing iOS shared scheme diff predates this work; do not overwrite.
Cloud: user confirmed agreement accepted. Xcode Cloud access works. Existing iOS Default workflow now has required iOS/iPad and watchOS scheme Test actions. Existing Internal TestFlight Build has Archive/FitnessTimer and no distribution post-action.

RED: /tmp/watch-red.log fails looking for edit.work against original UI. Replaced inline 36pt steppers with native editor buttons; removed ring and displayHeight layout. Timer/Controls vertical pagination preserves the session. Initial runs exposed unreliable touch paging around nested scroll views. Explicit Controls and Back to timer buttons now provide deterministic touch navigation; tests assert retained round counts.

Final sequential verification log: /tmp/watch-release-verify.log. Early parallel iPad launch failed simulator Busy/preflight; rerunning sequentially. Back-to-timer touch gestures were unreliable in Controls List; added an explicit return button and kept native vertical pagination. Tests assert preserved AMRAP count after return.

Visual verification caught footer overlap despite successful interaction tests. RED /tmp/watch-overlap-red.log asserts time.maxY 164.25 > pause.minY 141. GREEN /tmp/watch-overlap-green.log after replacing safeAreaInset with a VStack allocating real space to pager/list and actions. Screenshot .build/validation/watch-layout-corrected/8501DD81-AA42-4751-8664-D03819481684.png inspected: clock, progress and actions no longer overlap.
Added an explicit native Controls toolbar button as well as Back to timer; native touch scrolling alone was unreliable across differently sized pager content. The toolbar exposes an outer and inner accessibility button with the same identifier; tests target firstMatch for that single wrapped control, then assert round state after returning.
Default Cloud workflow now includes iPhone/iPad tests, corrected FitnessTimerWatch scheme for watchOS, Archive with no distribution, main and PR-to-main triggers. Configuration saved through App Store Connect after verifying actual values.
Expanded watch UI suite exceeds 180 seconds. Changed test runner default to 600 seconds; added real subprocess success/failure/timeout regression checks (6 Python tests now).

Primary full gate passed with the final layout and explicit navigation: Scripts/verify.sh exit 0, /tmp/watch-release-verify.log; 6 Python, 38 portable Swift, 40 unit tests per native platform, 6 iOS and 8 watch UI tests, Debug/Release, zero format/lint/compiler warnings. Watch result .build/Results/FitnessTimerWatch-20261030T170542Z.xcresult. The 40mm/49mm/iPad sequential matrix remains in progress.

Progress visibility regression: /tmp/watch-progress-red.log measured native progress bottom 158.5 against footer top 141. Native progress was replaced by a four-point capsule track. Fixed content uses ViewThatFits with scrolling only as a fallback, avoiding native ScrollView inset expansion at ordinary sizes. Phase/time/round and progress remain separate; the imminent-transition caption replaces the secondary round caption during the final countdown.
A parent page.timer identifier propagated onto plain SwiftUI children when the fixed layout fit, hiding their individual identifiers from XCTest. Removed that unused parent identifier rather than weakening the phase/countdown tests. The final sequential run is /tmp/watch-verified-final.log; the 40mm/49mm logs use /tmp/watch-verified-<UUID>.log.
Editor regression now exercises taps near left/right button edges and exact value changes.

Final corrected layout passes the entire default bounded gate with SIMULATOR_ID set to iPad mini: /tmp/watch-verified-final.log, exit 0. Debug/Release builds on both platforms, 6 Python tests, 38 portable Swift tests, 40 native unit tests per platform, 6 iPad UI tests and 8 watch UI tests. iPhone UI suite also passed in /tmp/watch-release-verify.log. Edge tap assertions and the progress/footer visibility regression are included in the final watch binary. No compiler/linter warnings or disabled tests.
Native results: /Users/ryan/src/fitnesstimer/.build/Results/FitnessTimer-20261030T172221Z.xcresult, /Users/ryan/src/fitnesstimer/.build/Results/FitnessTimer-20261030T172221Z.xcresult, /Users/ryan/src/fitnesstimer/.build/Results/FitnessTimerWatch-20261030T172418Z.xcresult, /Users/ryan/src/fitnesstimer/.build/Results/FitnessTimerWatch-20261030T172418Z.xcresult
The 40mm/49mm matrix and remote final-commit tests remain pending.

All local verification complete on final implementation a7ca65c:
- Full script with iPad mini and 42mm watch passed (/tmp/watch-verified-final.log).
- All 40 native unit and 8 watch UI tests also passed on SE 3 40mm and Ultra 4 49mm. Logs /tmp/watch-verified-2F716148-C6AB-44A3-B811-39D3D8E7173D.log and /tmp/watch-verified-400F0BC6-D465-4F89-96D8-3A0C1D8B708F.log. Both commands exited 0.
- Inspected captures in .build/validation/watch-40mm and watch-49mm: readable values, separate progress/footer, reachable editors at accessibility text. No claims about physical-device audio/haptics or wrist-down behavior.
- Commits 7c29371 and a7ca65c pushed to origin/main.
- Cloud FitnessTimer Default Build 5 uses a7ca65c. Native Xcode report shows Build and Archive completed, iOS tests running on eight destinations and watch tests on two.
- Final iOS product Cloud link: https://appstoreconnect.apple.com/teams/c59896d1-d6b6-4977-9799-dbd15b80a36d/apps/6828951924/ci/builds/076d587b-4204-41c6-9c00-41bd9f5feaa1
- Existing standalone watch product Default also triggered: https://appstoreconnect.apple.com/teams/c59896d1-d6b6-4977-9799-dbd15b80a36d/apps/6828952504/ci/builds/fde3bd89-2dac-4cdb-ad80-f7ca13ea53e8
Remote test results remain pending; do not mark them passed based on successful build-for-testing.

Remote verification COMPLETE on a7ca65c (2026-10-30 13:41 EDT). GitHub reports success for both FitnessTimer | Default and FitnessTimerWatch | Default. Xcode's Default Build 5 report verifies Build, required iOS Test (eight destinations), required watch Test (two destinations), and Archive. Watch results show 48 logical tests passed in two targets (128 parameterized runs), including all eight WatchWorkoutTests individually green on both Apple Watch Series 10 and Apple Watch Ultra 2/watchOS 27.0. iOS tests and archive succeeded. No publication/distribution was performed.
All acceptance gates are satisfied. Task documents remain in place rather than being archived, consistent with the user's cleanup preference. Any documentation-only follow-up commit has the same verified application/test sources.
