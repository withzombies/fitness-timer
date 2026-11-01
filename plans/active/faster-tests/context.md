# Context

## Baseline (build 69 verification, 2026-11-01)
- `verify.sh`: 20 min 13 s in total. The iOS job took 20 min 3 s, and the watch job 7 min 6 s ran alongside it.
- The serial sum of test times was 1,141 s on iOS and 391 s on watch. The slowest classes were LongTextLayoutTests (249 s),
  LanguageLayoutTests (238 s), LayoutTests (196 s; rotation 95 + 59 + 38 s), LaunchTests (112 s) and
  WatchWorkoutTests (233 s).
- The causes:
  - serial UI tests (`parallelizable: false`, `-parallel-testing-enabled NO`);
  - real waits (a 3 s lead-in on every start, 18 s to reach Complete);
  - iPhone rotations to `.portraitUpsideDown`, which the iPhone Info.plist does not support;
  - 44 `.keepAlways` screenshots, code coverage, and a separate Debug build that `build-for-testing` repeats.

## Changes
- Screenshots and coverage: removed every routine `capture`/`.keepAlways` attachment, and code coverage. XCTest still
  keeps failure screenshots. The watch store test keeps the shared `capture` helper.
- `ScaledTimerClock` (selected by `-uiTestClockScale`, 2–50) and `makeTimerClock(arguments:)` in
  `TimerDependencies.swift`. `withCleanStore()` uses a scale of 10; four lead-in tests pass `fastClock: false`.
  The frozen store clock wins over the fast clock.
- Rotation: one class per mode, separate paused and completed classes, and `supportedRotations` (iPad keeps upside
  down). The duplicate `LaunchTests.testRotationPreservesPausedSession` is deleted. The lifecycle test is split per
  mode.
- Long classes are split into one class per test under a base class that has only helpers (no inherited tests), in
  LongText, Language, Spanish, WatchLanguage and WatchWorkout.
- `verify.sh`: no separate Debug build, `-parallel-testing-enabled YES`, automatic iOS workers, 1 watch worker,
  and `UI_TEST_WORKERS`/`WATCH_UI_TEST_WORKERS` overrides. The test plans mark all targets parallelizable.
- Robustness found under parallel load:
  - a shared `reach()` waits for a real frame before it checks hittability ("Activation point invalid");
  - the rotation tests wait for Pause to be hittable after Start;
  - a watch `XCUIApplication.reveal()` scrolls lazy lists until a row exists and is hittable.
- Docs: README rewritten (features, requirements, getting started, development, testing, distribution, tags,
  localization, privacy, support, license). Behavior details moved to `docs/app-behavior.md`, where the stale
  Presets placement was corrected. AGENTS.md states the new test rules.

## Evidence
- RED–GREEN: `ScaledTimerClockTests` (missing type, then 4 passing tests); `test_verify.py` (parallel flags and build
  order failed first, then 8 passing tests).
- Run 1: the app did not compile (`??` across three clock types). This was fixed with `makeTimerClock`.
- Run 2 (493 s): iOS 182/183, watch 147/151. Watch rows were tapped before the lazy list created them, with 5 iOS
  and 5 watch clones running.
- Run 3 (449 s): different watch taps failed again under load. The watch test phase (187–270 s) is shorter than iOS
  (about 435 s), so one watch worker costs no total time.
- Run 4: the watch passed with one worker; iOS did not compile because of leftover attributes from a helper move.
  Both bundles are now compiled before each full run.
- Run 5 (455 s in total): watch passed 147/151 (4 device-only Double Tap skips) with one worker, with a 446 s test phase.
  iOS passed 182/183 with a 375 s test phase; `PresetTests.testPresetsWorkInLandscape` timed out in its 5 s
  stable-frame wait. The settling waits (stable frame, `reach`, rotation layout) are now 15 s; they still return as
  soon as the layout is stable.
- Run 6 (with the 15 s waits) was stopped before it finished, at the owner's request, to merge. Not yet proven:
  a fully green parallel run of both platforms. Run `Scripts/verify.sh` next and record the result.
