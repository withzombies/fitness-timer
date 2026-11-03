# Context: code review cleanup

## Source

- Date: 2026-11-02, from commit 6c7cd63 on main.
- A full review, file by file, with the workflow `full-code-review` (run `wf_4039c471-3ea`).
- 18 file-group reviewers and 3 cross-cutting reviewers: DI and composition, duplication and awkward APIs, dead code with grep evidence.
- One adversarial verifier for each reviewer. 210 findings went in: 200 were confirmed or corrected, and 10 were refuted.
- One lead reviewer merged the findings into plan.md and spot-checked the 10 with the most effect.
- 355 files were read: Swift sources and tests, Python scripts and tests, xcconfigs, plists, schemes, test plans, the project file, docs and plans.
- Manual spot check: item 10 (`WorkoutKeepAlive.swift:86-88` asks for Health access a second time) and item 47 (the watch path setter does not reset a completed session). Both are real in the code.

## Limits

- The review only read files. It did not run `Scripts/verify.sh` or xcodebuild.
- The research step of AGENTS.md (three comparable implementations) was not done in the review. Do it for each item that adds behavior (items 44-47, 54, 57), and record the sources here.
- Items 62 and 65 and the untracked `plans/active/background-live-activity-review/` folder need an owner decision. Closed 2026-11-02: item 62 is done (see the Item 62 evidence), and the owner deleted the folder on purpose (see the item 65 sub-item in `tasks.md`).

## Studied implementations

(Add the sources here as you do the items.)

## Item 17 evidence

- Saved `xcodebuild -showBuildSettings` (both schemes, the widget target and all targets, Debug and Release) and the built Release Info.plists (app, embedded appex, embedded watch app) before and after.
- Settings diff: only the deleted keys left. Keys that fell back to Xcode defaults: `ALWAYS_SEARCH_USER_PATHS` (YES), `GCC_TREAT_WARNINGS_AS_ERRORS` and `GCC_WARN_64_TO_32_BIT_CONVERSION` (NO), and `CODE_SIGN_IDENTITY` ("Apple Development", the current name for "iPhone Developer"). The repo has no C, ObjC, C++ or Metal sources, so none of these change a build. `BUNDLE_LOADER` on UI tests was empty, and `SKIP_INSTALL` on test bundles defaults to YES, so both resolved values are unchanged. The widget gains `INFOPLIST_KEY_CFBundleDisplayName`.
- Built Info.plists: identical before and after for all three bundles.
- The Release build, and build-for-testing for both schemes, finish with 0 warnings.
- Not done here: the signed archive before the next release (the plan's archive check for signing).

## Item 18 evidence

- Shared schemes are now `FitnessTimer` and `FitnessTimerWatch`. `xcodebuild -list` also shows `FitnessTimerWidgets`, which Xcode makes automatically and which is not committed.
- `xcodebuild -showTestPlans`: `FitnessTimer` has `FitnessTimer` (default) and `FitnessTimerStore`. `FitnessTimerWatch` has `FitnessTimerWatch` (default) and `FitnessTimerWatchStore`. The default plans did not change, so Cloud Test actions that use the default plan do not change. A Cloud run was not done for this item.
- `PYT` passes. `build-for-testing -scheme FitnessTimer -testPlan FitnessTimerStore` on the iOS 27.2 verification simulator has 0 warnings.
- Store captures went to `STORE_OUTPUT_DIR=/tmp/store18/out`, so the committed PNGs did not change. On iPhone 17 Pro Max (iOS 26.5), 4 `StoreScreenshotTests` failed with "not hittable". This is the known iOS 26.5 problem, not the scheme change. The iPhone run passed on the iOS 27.2 verification simulator (`STORE_IPHONE_ID`). The watch run passed with `STORE_DEVICES=watch STORE_SLOTS=watch-46mm`.

## Item 19 evidence

- `.gitignore` lost `DerivedData/`, `*.xcresult/`, `*.py[cod]`, `*.xcuserstate` and `*.xcscmblueprint`. Scripts write derived data and result bundles under `.build/`, Python 3 writes bytecode in `__pycache__/`, and `*.xcuserstate` lives in `xcuserdata/`. `git status --ignored --porcelain` lists the same ignored paths before and after.
- `.swiftformat`: `--indent 4` and `--self remove` are the defaults; `--exclude .build` only. `swiftformat --lint .`: 0/109 files need formatting, the same 109 Swift files as before.
- `.swiftlint.yml`: `FitnessTimerWidgets` is now linted (108 files, was 106); `reporter: xcode` is the default. `swiftlint lint --strict`: 0 violations.

## Item 20 evidence

- `distribute.py`: the archive-stage bundle checks are gone; `inspect_app` still checks bundle metadata, signing and entitlements on the exported IPA. The manifest keeps `verification_log_sha256` in place of the `verification` dict and `bundle_verified`. Manifests written before this change no longer load (no backward compatibility needed).
- `store_assets.py`: `check` is gone (`test_store_outputs.py` still calls `check_all`); `compose` no longer writes the listing files; `listing` is the only writer. `store_listings.py` lost the unused `"name"` field.
- `PYT`: 98 tests pass. `store_assets.py listing --out <empty dir>` output equals the committed listing files. `swiftformat --lint .` and `swiftlint lint --strict` are clean.
- Not done here: a real `distribute.py build` and upload; they need signing keys and a release.

## Item 21 evidence

- Spanish layout checks now use the shared `exerciseModes` and `exerciseAccessibilitySizes` helpers (the mode check now also asserts one-line buttons, both round buttons and runs the real lead-in). The accessibility helper checks `subtitle.frame.height > 20` for every language. No real line wrap was found.
- `StoreScreenshotTests`: the three Duo tests are gone; the phone EMOM, AMRAP and Intervals tests also run on the Duo and name their attachments `duo-…`. `store(_ id:)` has one parameter. The iPad landscape test and `PresetTests` use `rotateAndWaitForLayout`, which now also waits until the viewport shape matches the orientation.
- Phone UI tests on the iOS 27.2 verification iPhone (12 tests) and on iPad Air 11-inch (M4) iOS 27.2 (10 tests, rotation classes included): all pass. `PresetTests.testPresetsWorkInLandscape` took 135 s on the iPhone because of two 60 s "wait to idle" stalls after typing, not the rotation wait (2 s); on iPad it took 17 s.
- Store attachment names: the Store plan on the verification iPhone gives `store-modes/emom/amrap/intervals/rest`; with `TEST_RUNNER_STORE_DEVICE=duo` on the iPhone Duo simulator it gives `store-duo-emom/amrap/intervals` and skips the rest. `STORE_DEVICES="ipad watch" STORE_LANGUAGES=en` with `STORE_OUTPUT_DIR` in a temp folder composed 5 assets.
- Not done: the full `STORE_DEVICES=duo` script run. `Scripts/duo_pose.applescript` fails with "osascript is not allowed assistive access", so the Duo was not unfolded and no Duo composition was made.
- `PYT` 98 pass, `SWT` 174 pass, build-for-testing of both schemes 0 warnings, `swiftformat --lint .` and `swiftlint lint --strict` clean.

## Section A gate (2026-11-02)

- Full `Scripts/verify.sh` with the phone and watch verification simulators: the watch plan, lint, format, Python tests and package tests passed. The iPhone plan failed 3 of 52: the unit tests did not start on a cold simulator ("No such process"), `JapaneseAccessibilityLayoutTests` ("mode.rest not reachable") and `RussianModeLayoutTests` (the app launched in English).
- Each failure passed when run alone. Then the full iPhone plan ran in parallel on a booted simulator: TEST SUCCEEDED, 297 test cases passed, 0 failed.
- Follow-up: `verify.sh` does not boot the simulators before it runs the tests, so a cold simulator can fail to launch the unit-test host.
- Not checked by hand: the item 15 VoiceOver label on a paused Lock Screen card, and the item 21 Duo screenshot run (osascript needs Accessibility access).

## Item 33 evidence

- `hold(_:onHeld:)` became `hold()` and `release()`; `onHeld` and its test are gone. `play`, `stop`, `release` and `queueHold` share `enqueue(cancellingCue:_:)`: only `play` and `stop` cancel a pending cue, as before.
- `AudioCuePlayerTests` 9 pass with unchanged `calls` arrays; build-for-testing of both schemes 0 warnings; format and lint clean.

## Item 36 evidence

- `submit_release.get_or_none(api, path)` returns None for HTTP 404 and raises other statuses; it replaces the three try/except sites (release hydration, `resolve_build`, the Beta App Review lookup in `promote`).
- `wait_until(check, deadline, message, …)` checks before it reads the clock, so a zero timeout still makes one check. `resolve_build` and `wait_internal` use it with their own deadlines and resume text; the `time.monotonic` patches in `test_distribute.py` are gone (the tests pass a timeout of 0).
- `checked_build` returns `b if build_ready(b) else None`: INVALID and FAILED now raise RuntimeError ("Apple rejected build processing"), which `distribute.main` still reports.
- RED: the new `get_or_none` and check-first `wait_until` tests failed with AttributeError/TypeError before the change. `PYT` 102 pass. `swiftformat --lint .` and `swiftlint lint --strict` clean (no Swift changed).

## Item 42: one "go again" id

- The phone completion screen's "GO AGAIN" used `timer.start`, the setup Start id; the watch already used `timer.restart`. The phone now uses `timer.restart` too.
- RED: `CompletionRestartTests` (new) finished a short Intervals workout and timed out looking for `timer.restart`. GREEN after the id change. The test keeps the default 5 rounds: one 5 + 5 second round ends again within about a second on the 10x clock, before the restart can be seen.
- `CompletedRotationTests` checked `timer.start` on the completion screen; it now checks `timer.restart`. Its first run failed earlier, at line 89 (one of three `work.decrease` taps was lost: 50 seconds, not 15); a rerun passed. That flake is in code this item did not change.
- Checks: `swiftformat --lint .`, `swiftlint lint --strict`, FitnessTimer build-for-testing, `CompletionRestartTests` and `CompletedRotationTests` on the iOS 27.2 verification simulator.

## Item 37 evidence

Recorded after the commit (723f734); the commit itself added no evidence.
- RED, reconstructed: the 723f734 tests run against the 723f734^ scripts fail on the new names only: `AttributeError` for `LISTINGS` (5 tests) and `WATCH_FILES` (1, including `test_watch_slot_lists_the_four_raw_captures_in_upload_order`). The old behavior was already correct; the change renames and merges tables. (The other errors in that run came from the temp copy, which had no Design/, project or catalog files.)
- `PYT` after the change: 103 tests pass.
- `python3 Scripts/store_assets.py listing --out <empty dir>` writes 11 files; `cmp` shows each is byte-identical to `Marketing/AppStore/listing*.md`.
- `swiftformat --lint .` and `swiftlint lint --strict` clean (no Swift changed).

## Item 43 evidence

Recorded after the commit (e693832) from the implementer's report; the commit itself added no evidence and these runs were not repeated.
- `bash -n Scripts/store_screenshots.sh` passed.
- `STORE_DEVICES=watch STORE_LANGUAGES=en STORE_OUTPUT_DIR=$(mktemp -d) Scripts/store_screenshots.sh` captured on the 42mm watch. Compose was not checked for that run.
- `python3 Scripts/store_assets.py icons` rendered the icons; a pixel comparison with the committed PNGs matched. The rendered icons were then restored, because ImageMagick writes PNG date/time chunks and the bytes change on every run. This replaced the planned `git diff --stat` icon check. Follow-up recorded in item 61 (`png:exclude-chunks=date,time`).
- `CHROME` now also sets the compose default Chrome binary.
- Deviation: item 43 started before item 61 was done, although item 61's step for `render_icons.sh` depended on it; that step is now gone from item 61.

## Section B gate

- 2026-11-02, branch `code-review-cleanup` at 721de1d. One complete run: `SIMULATOR_ID=2CA18573-9D71-42A3-AD12-277AA33103D9 WATCH_SIMULATOR_ID=07868512-1648-4CC5-B2E1-C8EC242BA565 Scripts/verify.sh` exited 0 in 10:08 wall time. No fix commits were needed.
- SwiftFormat lint, SwiftLint strict, Debug and Release builds and the tools harness (184 tests in 25 suites) passed.
- FitnessTimer (iOS 27.2 verification simulator): passed, 305 test cases. Results: `.build/Results/Verification-20261102T212911Z-bwHngw/FitnessTimer.xcresult`.
- FitnessTimerWatch (watch verification simulator): passed. 181 Swift Testing tests in 23 suites, and 19 XCTest cases with 4 skipped and 0 failures. The 4 skips are the existing `WatchDoubleTapTests` skip ("The watchOS simulator does not deliver Double Tap to apps; run on a Series 9 or later"). Double Tap is not verified on a device.
- Speed: test jobs started at 16:29:11. iOS finished at 16:36:15, the watch at 16:39:12. With one watch worker (`WATCH_UI_TEST_WORKERS` default 1) the watch UI tests ran one after another (588 s), so the watch, not iOS, set the wall time. That is the opposite of the comment in `Scripts/verify.sh` ("the watch still finishes before iOS"). Slowest watch tests: `WatchModeLifecycleTests` 115 s, `WatchCountdownTests` 85 s, `WatchIntervalEditorTests` 57 s. Slowest iOS tests: `PresetTests.testPresetsRemainReachableAtAccessibilityTextSizes` 109 s, `SpanishAccessibilityLayoutTests` 104 s. Not changed here; a follow-up can try 2 watch workers or split the slow watch classes, and must then correct the script comment.

## Item 44 research

- Apple, Audio Session Programming Guide, "Responding to Interruptions" (developer.apple.com/library/archive/documentation/Audio/Conceptual/AudioSessionProgrammingGuide/HandlingAudioInterruptions/HandlingAudioInterruptions.html): on `.began` stop and save state; on `.ended` reactivate the session when appropriate; on a media services reset reactivate the session, without registering the observers again.
- signalapp/Signal-iOS, `Signal/Calls/CallAudioService.swift`: the audio service itself owns the `mediaServicesWereResetNotification` observer and keeps the observer tokens in an array.
- home-assistant/iOS, `Sources/CarPlay/Templates/QuickAccess/CarPlayAssistSession.swift` and its test: the audio-owning class observes interruption and reset notifications, stops on `.began`, and tests post the notifications to drive it.
- Lesson applied: `AudioCuePlayer` owns both observers on an injected `NotificationCenter` for its whole life; `.began` calls `stop()`, `.ended` and a reset switch a held session on again. Tests post on a private center.
- Verification: `AudioCuePlayerTests` 12/12 on the iOS 27.2 verification simulator; watch build-for-testing passed; tools harness 184 tests passed. RED was the compile failure of the new tests (no `handleInterruption`, `handleMediaServicesReset` or `notifications:`). A phone-call test on a device was not done.

## Item 45 research

- apple/swift-argument-parser (github.com/apple/swift-argument-parser): the command line is parsed once into one typed struct, and the rest of the program reads its properties. Invalid input is rejected and never reaches the program. Lesson: one `LaunchOptions` value, built once in each app init. An invalid value becomes "not set" (nil), so a launch never fails.
- Apple, `XCUIApplication.launchArguments` and `ProcessInfo.arguments` (developer.apple.com/documentation/xctest/xcuiapplication/launcharguments): a UI test sets strings before `launch()`, and the app reads them back from `ProcessInfo.processInfo.arguments`. Lesson: the strings belong to the app and the UI test only, so the app keeps them in one place.
- Swift by Sundell, "Launch arguments in Swift" (swiftbysundell.com/articles/launch-arguments-in-swift): one handler type at app start reads all the launch arguments, so the app does not scan them in many places. Lesson: one type holds the six argument names, and the app's factories take the parsed value.
- Applied: `FitnessTimer/Timing/LaunchOptions.swift` is `nonisolated`/`Sendable` and portable. `makeTimerClock(_:)` and `makeWorkoutStore(_:)` take it. `fromArguments`, `makeCuePlayer`, `makeBackgroundAccess`, `hardwareSupportsHaptics`, `AudioCuePlayer.isMuted`/`muteArgument` and the per-type argument constants are gone. The app inits now choose the cue mute, the haptics hardware and the Health access directly.
- RED: `LaunchOptionsTests` (new) did not compile ("cannot find 'LaunchOptions' in scope"). GREEN: `SWT` 187 tests pass. Both schemes pass build-for-testing. On the iOS 27.2 verification simulator, `LaunchOptionsTests` (7) and `CueControlTests` (3) pass.
- Deleted the parse tests in `ScaledTimerClockTests`, `FrozenTimerClockTests`, `AudioCuePlayerTests` and `WorkoutStoreTests`. `HapticFeedbackPlayerTests.swift` contained only parse tests, so the whole file is gone. The clock behavior tests remain.
- Follow-up (review): the research docs now name `makeWorkoutStore(_:)`, the `LaunchOptions.assumesHapticHardware` check in `FitnessTimerApp.init` and `LaunchOptionsTests.swift`.

## Item 46 research

- Swift Evolution SE-0329, "Clock, Instant, and Duration" (github.com/swiftlang/swift-evolution/blob/main/proposals/0329-clock-instant-duration.md): APIs such as `Task.sleep` take a clock, and the proposal shows a manual clock that "allows for the manual advancement of time in a deterministic manner". Lesson: code that waits must take its clock, so a test can step it.
- apple/swift-async-algorithms, `Sources/AsyncAlgorithms/Debounce/AsyncDebounceSequence.swift`: `debounce(for:tolerance:clock:)` takes the clock as a parameter, and the short overload passes `.continuous`. Lesson: inject the clock with the real clock as the default, so the call site in the app does not change.
- pointfreeco/swift-clocks README and "Open Sourcing swift-clocks" (pointfree.co/blog/posts/82-open-sourcing-swift-clocks): a model takes its clock in its initializer; tests pass a controllable clock and step it, previews pass an immediate clock. Lesson: tests step a base clock and never wait for real time.
- Applied: `FrozenTimerClock(elapsed:base:)` waits on its base clock (default `ContinuousTimerClock()`, the same 50 ms tick as before), then holds `elapsed`. `SteppedClock` moved from `ScaledTimerClockTests.swift` to `SessionFixture.swift` and now calls `await Task.yield()`, so a session's update loop on it does not hold the main actor. The session test keeps its trailing `reset()`, which stops that loop.
- RED: `swift test --filter FrozenTimerClock` did not compile ("extra argument 'base' in call"). GREEN: `SWT` 187 tests pass. SwiftFormat and SwiftLint strict are clean. Both schemes pass build-for-testing on the verification simulators. No UI test was run: `makeTimerClock` still builds `FrozenTimerClock(elapsed:)` with the same default tick.

## Item 47 research

- Apple, NavigationStack (developer.apple.com/documentation/swiftui/navigationstack): with a path binding, "the stack adds items to the collection as it adds views to the stack and removes items when it removes views", including the Back button. Lesson: the path setter sees every Back tap, so it is the one place to clear per-screen state.
- Apple, Migrating to new navigation types (developer.apple.com/documentation/swiftui/migrating-to-new-navigation-types): move programmatic navigation to the enclosing stack's path. Lesson: the path, not the destination view's lifetime, owns navigation side effects; a destination view can be kept or rebuilt.
- Apple, ScenePhase (developer.apple.com/documentation/swiftui/scenephase): read in an `App`, the phase is an aggregate of all scenes; read in a view, it is the phase of that view's scene. Lesson: app-wide work such as the session's foreground state belongs in the `App`, which the single-scene watch app has.
- Applied: the watch path setter calls `session.reset()` when the session is not locked, then stores the mode. The completion screen reads `session.configuration.mode`, so it describes the finished workout. A second commit moves the `scenePhase` handling from `WatchTimerRootView` into `FitnessTimerWatchApp`.
- RED: `WatchModeSwitchAfterCompletionTests` (new) failed at `XCTAssertTrue(app.buttons["timer.start"].waitForExistence(timeout: 3))`; AMRAP opened on the EMOM completion. GREEN: it passes with `WatchCompletionTests` on the watch verification simulator.

## Item 48 research

- pointfreeco/swift-clocks README (github.com/pointfreeco/swift-clocks): `ImmediateClock` "does not suspend when sleeping" and `UnimplementedClock` fails when it is used. Lesson: a test clock must not leave a task asleep; `ManualTimerClock.waitForNextUpdate()` now throws `CancellationError`, so the update loop ends at once and the cleanup-only `reset()` lines are gone.
- Martin Fowler, "Eradicating Non-Determinism in Tests" (martinfowler.com/articles/nonDeterminism.html): "Never use bare sleeps to wait for asynchronous responses." Lesson: tests move time by hand and call `refresh()`; nothing depends on a sleeping task.
- swiftlang/swift-testing, `ParameterizedTesting.md`: in a loop, "it may be unclear which value failed". Lesson: one behavior per test, so `restCuesPauseAndInvalidActions` became six tests (lead-in, no work countdown, paused, recovery countdown, away recovery, after reset).
- Applied: the mute test expects exactly one more `stop()`; the haptics test no longer checks `stopCount`; the suspension test expects no cue (`== cuesBefore`) and says four phases; `startAndResume...` is `startBeginsTheKeepAliveInEveryMode`; fixture comments describe today's behavior.
- RED: with the `didSet` `cues.stop()` commented out, `mutingStopsAudioAndDoesNotReplayOnUnmute` failed (`stopCount → 1`, `stopsBefore + 1 → 2`). The old `> 0` check passed, because `start` also stops. GREEN: `SWT` 192 tests pass; SwiftFormat and SwiftLint strict are clean; the FitnessTimer scheme passes build-for-testing on the iOS 27.2 verification simulator. No UI test was run: only unit tests changed.

## Item 50 evidence
- Test-only item: no new behavior, so no outside research.
- Added haptics expectations (empty, corrupt, round trip), `select(nil)` persistence and a duplicate rename that leaves stored presets unchanged.
- Mutation check: `?? false` for haptics failed `emptyStoreUsesDefaults` and `corruptValuesFallBackToDefaults`; removing `store.selectedMode = mode` failed `remembersValidConfigurationsAndSelection`; skipping only the nil write failed the new `select(nil)` expectation. Both mutations undone.
- `SWT` passed.

## Item 51 research

- Apple, "Preparing your app's text for translation" (developer.apple.com/documentation/xcode/preparing-your-apps-text-for-translation): use `LocalizedStringResource` "as the type for passing strings", in views and in general Swift code. Lesson: the domain builds the result line as resources, and each view only draws `Text(line.text)`.
- Apple, `LocalizedStringResource` reference (developer.apple.com/documentation/foundation/localizedstringresource): the resource keeps its key, bundle and `locale`, and resolves late. Lesson: tests set `locale` and resolve with `String(localized:)`; `.catalog` finds the strings in the app and in the Swift package.
- Apple Developer Forums 776458, "Custom SwiftUI view with localization support similar to the SwiftUI Text view": a resource given to `Text` resolves in the environment locale at render time. Lesson: keep passing resources, not `String`s, so the views follow the app language.
- Applied: `CompletionLine` (text and spoken) and `LocalizedStringResource.rounds(_:)` in `WorkoutStage.swift`; `CompletionSummary` is gone; the phone, the external display, the watch and `spokenSummary` use them. The watch still shows only the round count for AMRAP. The catalog entry "%@ complete" now has a comment.
- RED: `CompletionLineTests` (EMOM and AMRAP, English and Spanish, plural rounds) failed to compile (`cannot find 'CompletionLine' in scope`, `no member 'rounds'`). GREEN: `SWT` 197 tests pass; `test_source_strings.py` passes; SwiftFormat and SwiftLint strict are clean; both schemes pass build-for-testing on the verification simulators with no warnings. No UI test was run: the strings are the same, and the unit tests cover them.

## Item 53 evidence
- Refactor item: the layout values do not change, so no outside research.
- The plan's "cases listed in features-running-6" are not in the plan or here. The new tests cover each term of the arithmetic instead: narrow EMOM with rail, EMOM over 20 rounds without rail, compact muted AMRAP, rest mode (never wide; open work stacks two control rows), wide intervals (side column, schedule height), wide AMRAP, the 56 and 80 minimum heights, and the 540-point landscape rule.
- Applied: `FitnessTimer/Domain/RunningLayout.swift` holds the compact flag, spacing, spacer length, control and rail heights, display and side widths, schedule height and display height that `RunningWorkoutView` computed inline. `RunningLayout.isWide(size:isAccessibilitySize:)` replaces the inline rule in `WorkoutView`, which the setup screen also uses. The preparation and completion layouts are unchanged. Both files are phone-only membership exceptions for the watch targets.
- RED: `RunningLayoutTests` failed to compile (`cannot find 'RunningLayout' in scope`). GREEN: `SWT` 207 tests pass; SwiftFormat and SwiftLint strict are clean; both schemes pass build-for-testing on the verification simulators with no warnings; `LayoutTests`, `RestRotationTests`, `EmomRotationTests`, `AmrapRotationTests`, `IntervalsRotationTests` and `PoseLayoutTests` pass (a parallel run first failed to launch the runner on a simulator clone; the serial run passed).

## Item 54 research

- Apple, `HKWorkoutSession.h` in the iOS 27.2 SDK (`@property (weak, nullable) id<HKWorkoutSessionDelegate> delegate`): the session holds its delegate weakly. Lesson: `HealthWorkoutSession` stores the log delegate, and `WorkoutKeepAlive` keeps that struct (through its `start` closure) for the life of the app, so the late running -> ended callback after `end()` still reaches the log.
- Apple, `NSNotification.h` / `addObserver(forName:object:queue:using:)`: the call returns the token that deregisters the observer, and a `nil` queue runs the block on the posting thread. Lesson: take the `NotificationCenter` as a parameter, so a test posts `willTerminateNotification` on its own center and sees the release.
- Point-Free, swift-dependencies (github.com/pointfreeco/swift-dependencies, docs and discussion 177): model a live dependency as closure endpoints, with the live value as the default and a test value per test. Lesson: inject `startWorkoutSession` as a closure that returns its end handler, with `HealthWorkoutSession().start` as the default.
- Applied: `AudioHolding` in `TimerDependencies.swift` (`AudioCuePlayer` conforms); `HealthWorkoutSession.start()` in `HealthWorkoutAccess.swift` now owns the HealthKit store, the configuration and the delegate; `WorkoutKeepAlive.init(cues:notifications:startWorkoutSession:)`. The background task bridge stays on `UIApplication.shared` (the plan does not inject it); the unit tests run in the app host, so it works there.
- RED: `WorkoutKeepAliveTests` failed to compile (`cannot find type 'AudioHolding' in scope`, extra arguments in the `WorkoutKeepAlive` call). GREEN: the 4 `WorkoutKeepAliveTests` and the `AudioCuePlayerTests` pass on the iOS 27.2 verification simulator; `SWT` 207 tests pass (the new file is iOS only); SwiftFormat and SwiftLint strict are clean; both schemes pass build-for-testing with no warnings.
- Not done: the background behavior on a physical device (the plan's risk note). Check it before the next TestFlight build.

## Item 55 research

- Python, `re` module docs (docs.python.org/3/library/re.html): `\s` matches `\n` in a `str` pattern, and `finditer` yields `Match` objects whose `start()` is an index into the whole string. Lesson: run `LITERAL` over the whole file text, so `\s*` after the call crosses the line break.
- GNU gettext, "Invoking the xgettext program" (gnu.org/software/gettext/manual/html_node/xgettext-Invocation.html): the extractor finds `gettext (` and its string on the next line and still writes a `#: file:line` reference. Lesson: a string scanner reads calls across lines and reports the line of the literal.
- SourceKitten, `StringView.swift` (github.com/jpsim/SourceKitten, used by SwiftLint): it keeps a file-wide offset and maps it to a line afterwards. Lesson: compute the line number from the match offset (newline count before it), not from a per-line loop.
- Applied: `source_literals()` in `Scripts/tests/test_source_strings.py` scans the file text and reports `source.count("\n", 0, match.start(1)) + 1`. The scan now also finds `WorkoutDraft.spokenSummary` (intervals) and the `help.about` / `help.tv` keys in `AppInformationView`; the scan finds 136 literals (the line-by-line scan found 133 on the same tree; the plan's "150" no longer matches the code), and all are in the catalog.
- RED: the new `assertIn` for the intervals VoiceOver summary failed (`not found in {...}`). GREEN: `test_source_strings` 2 tests pass; `PYT` passes; SwiftFormat and SwiftLint strict are clean. No Swift file changed, so no build or UI test was run.

## Item 56 research

- POSIX Shell Command Language, "Parameter Expansion" (pubs.opengroup.org/onlinepubs/9799919799/utilities/V3_chap02.html): `${parameter:-word}` substitutes `word` when the parameter is unset or null. Lesson: `SIMULATOR_ID=""` reaches the by-name path, so the test sets empty IDs, not unset ones.
- Python, `subprocess` docs (docs.python.org/3/library/subprocess.html): `env` replaces the whole child environment and `capture_output` keeps stdout and stderr apart. Lesson: run the real `verify.sh` with a controlled environment and fake tools on `PATH`, and read the error text from stderr.
- bats-core, "Writing tests" (bats-core.readthedocs.io/en/stable/writing-tests.html): `run` keeps the exit status and the output so a test asserts both. Lesson: assert the non-zero exit and the exact error message together.
- Applied: the fake `xcrun` in `Scripts/tests/test_verify.py` answers `simctl list` with an inventory (a same-named "Watch" on iOS is a decoy), the fake `python3` runs the copied `select_simulator.py`, and `test_empty_simulator_ids_select_each_simulator_by_name` checks both selections and every xcodebuild destination. `select_simulator.py` now names the platform and that platform's settings (`WATCH_SIMULATOR_NAME or WATCH_SIMULATOR_ID` for watchOS).
- RED: the two message tests in `test_select_simulator.py` failed (`"No available watchOS simulator named 'Unavailable'" not found in "No available simulator named 'Unavailable'. Set SIMULATOR_NAME or SIMULATOR_ID."`). The by-name verify test passed at once, because the path already worked; it failed when `verify.sh` lost its `watchOS` argument (mutation check, reverted). GREEN: `PYT` passes; SwiftFormat and SwiftLint strict are clean. No Swift file changed, so no build or UI test was run.

## Item 57 research
- Apple, "Placing content in a bundle" (developer.apple.com/documentation/bundleresources/placing-content-in-a-bundle): on iOS an app extension lives in the app's `PlugIns/` folder. Lesson: find the widget extension as `PlugIns/*.appex` and require exactly one, as `Watch/*.app` is required for the watch app.
- Apple Developer Forums, DTS answer in thread 730234 (developer.apple.com/forums/thread/730234): App Store validation rejects an extension whose `CFBundleShortVersionString` (and `CFBundleVersion`) differs from the containing app; check the values in the built archive, not only the build settings. Lesson: read the extension's own Info.plist from the exported IPA and compare it with the phone's version and number.
- fastlane-plugin-versioning (github.com/segecey/fastlane-plugin-versioning, rubydoc 0.4.4): versions are set per target, and an extension Info.plist may only hold `$(MARKETING_VERSION)`-style variables. Lesson: each embedded target can drift on its own, so check every embedded bundle, not the phone alone.
- Applied: `check_bundle_metadata(bundles, version, number)` takes `(info, bundle id)` pairs; `embedded_bundles(app)` requires one watch app and one `PlugIns/*.appex`; `inspect_app` checks identity, versions and signing for the app, the watch app and `dev.aquilon.fitnesstimer.widgets`, and keeps the Assets.car / privacy / font / sound check on the app and watch app only (the extension ships no Assets.car, privacy manifest or WAVs).
- RED: `test_bundle_versions_and_embedded_identities_must_match` failed with `TypeError: check_bundle_metadata() missing 1 required positional argument: 'number'`; `test_app_must_embed_exactly_one_watch_app_and_one_extension` failed with `AttributeError: module 'distribute' has no attribute 'embedded_bundles'`. GREEN: `PYT` (106 tests) passes; SwiftFormat and SwiftLint strict are clean.
- Real build: in place of a new `distribute.py build` (it needs a clean tree, a new build number and App Store Connect access), `inspect_app` ran on the signed export of build 113 (`.build/distribution/eebec70b3bb8-113/export/*.ipa`, unzipped to a temporary folder). It passed for `1.0.0`/`113`, including `codesign --verify`, profile team and entitlements of the `.appex`, and rejected `114` with "Embedded bundle identity or versions do not match the phone app".

## Item 58 research
- Apple, App Store Connect API "Modify a TestFlight Build Localization" (developer.apple.com/documentation/appstoreconnectapi/patch-v1-betabuildlocalizations-_id_): `PATCH /v1/betaBuildLocalizations/{id}` changes `whatsNew`, the "What to Test" text for one locale. Lesson: the tests check the PATCH target id and that the readback carries the new `whatsNew`.
- fastlane, `pilot/lib/pilot/build_manager.rb` (github.com/fastlane/fastlane): `update_localized_build_review` takes the changelog as an option, patches an existing localization and posts a new one when the locale is missing. Lesson: pass the notes in as an argument (`tester_notes(api, identifier, notes)`) and test both the PATCH and the POST path.
- Python, `unittest.mock` docs (docs.python.org/3/library/unittest.mock.html): `patch.object` replaces an attribute for the test scope, and a function `side_effect` runs with the mock's arguments. Lesson: patch `distribute.run` with a function that writes the altool log, so the real `upload` runs end to end with no subprocess.
- Applied: `NOTES` holds the What to Test path; `upload` reads it and passes the text to `tester_notes(api, identifier, notes)`. New tests: PATCH of the existing en-US entry, POST with locale, text and build relationship, a readback mismatch raises "Tester notes were not saved", and `test_upload_happy_path_records_each_step` checks the exact order of altool and API calls and the saved manifest (`upload_attempted`, `upload_succeeded`, `build_id`, `delivery_log_sha256`, `internal_delivered`).
- RED: the three tester-notes tests failed with `TypeError: tester_notes() takes 2 positional arguments but 3 were given`; the happy-path test failed with `AttributeError: module 'distribute' has no attribute 'NOTES'` (its call order already matched). GREEN: `PYT` (110 tests) passes; SwiftFormat and SwiftLint strict are clean. No Swift file changed, so no build or UI test was run.

## Item 59 research
- Apple, "Generating Tokens for API Requests" (developer.apple.com/documentation/appstoreconnectapi/generating-tokens-for-api-requests): the token takes the issuer ID (`iss`), the key ID (`kid` header) and the `.p8` private key (ES256). The fetched page rendered only its title, so this lesson uses the documented token structure. Lesson: these three values are the whole client configuration, so `AppStoreAPI(issuer, key_id, private_key)` takes them as arguments.
- fastlane, `app_store_connect_api_key` action (docs.fastlane.tools/actions/app_store_connect_api_key/): `key_id`, `issuer_id` and `key_filepath`/`key_content` are read once into one key hash that is passed to the other actions. Lesson: read the credentials once into one value (`Credentials`) and pass it to signing, upload and the API client.
- The Twelve-Factor App, "Config" (12factor.net/config), with Python `typing.NamedTuple` (docs.python.org/3/library/typing.html#typing.NamedTuple): config comes from the environment, and a typed NamedTuple holds it. Lesson: only the entry point (`read_credentials`, `submit_release.main`) reads `os.environ`; the rest of the code takes values.
- Applied: `distribute.Credentials(issuer, key_id, key)` comes from `read_credentials()` (the old `key_path()`, which now also reads the issuer); `signing_arguments`, `build_local` and `upload` take it; `main` makes `AppStoreAPI(credentials.issuer, credentials.key_id, credentials.key.read_text())`; `api_client` is deleted. `submit_release.main` reads its three variables and passes them to `AppStoreAPI`.
- RED: `test_signing_arguments_use_given_credentials` and every `LocalDistributionTests` setUp failed with `AttributeError: module 'distribute' has no attribute 'Credentials'`; `test_successful_empty_response_is_supported` (now with an empty environment and a check of the JWT issuer, key and `kid`) failed with `TypeError: __init__() takes from 1 to 2 positional arguments but 4 were given`. The upload tests run with an empty environment and check the altool `--api-key`/`--api-issuer` arguments. GREEN: `PYT` (111 tests) passes; SwiftFormat and SwiftLint strict are clean. No Swift file changed, so no build or UI test was run.

## Item 60 research
- Python, `urllib.error` docs (docs.python.org/3/library/urllib.error.html): `HTTPError` carries `code`, `reason` and `headers`, and its body is a file-like object. Lesson: the status and the reason phrase are always there, even when the body cannot be parsed, so the fallback message is `error.reason`.
- Python, `json` docs (docs.python.org/3/library/json.html): `json.loads` raises `JSONDecodeError`, a `ValueError` subclass, for invalid JSON, and `UnicodeDecodeError` (also a `ValueError`) for bytes that are not UTF-8/16/32. Lesson: one `except ValueError` covers an HTML page and a body in a wrong encoding.
- requests, `src/requests/models.py` (github.com/psf/requests): `raise_for_status` builds its error from `status_code` and `reason` only and never needs the body. Lesson: the status is the stable part of an HTTP error; body details are optional extra text.
- Applied: `AppStoreAPI.__call__` parses the error body in `try/except ValueError` and falls back to `error.reason`, so it still raises `AppStoreAPIError(error.code, ...)`. New test `test_non_json_error_body_keeps_the_http_status` sends a 502 with `<html>Bad Gateway</html>` and checks status 502 and the message "App Store Connect HTTP 502: Bad Gateway".
- RED: the test failed with `json.decoder.JSONDecodeError: Expecting value: line 1 column 1 (char 0)`. GREEN: `PYT` (112 tests) passes; SwiftFormat and SwiftLint strict are clean. No Swift file changed, so no build or UI test was run.

## Item 61 research

- Python docs, `__main__` (https://docs.python.org/3/library/__main__.html): put the work in `main()` behind `if __name__ == "__main__"`, so an import defines functions without side effects. Applied to `generate_sounds.py`, which wrote WAVs at import.
- W3C PNG specification, IHDR (https://www.w3.org/TR/png-3/): colour type 2 is truecolour and 6 is truecolour with alpha, at file byte 25; date text and tIME chunks are ancillary. The icon guard reads only the header, like the screenshot guard.
- ImageMagick defines (https://imagemagick.org/defines/): `png:exclude-chunk(s)` drops ancillary chunks from PNG output. Verified locally with ImageMagick 7.1.2-26: two `store_assets.py icons` runs now give identical bytes.

## Item 61 evidence

- RED: `test_generate_sounds.py` failed with `AttributeError: module 'generate_sounds' has no attribute 'TONES'` / `'main'`; the icon tests failed with `no attribute 'check_icons'`; changing the Italian work word to "Lavoroo" failed `test_store_languages_use_the_catalog_phase_names` (`'Lavoroo' != 'Lavoro'`).
- `python3 Scripts/generate_sounds.py` rewrote the WAVs with no git diff.
- Icons re-rendered once without date/time chunks: `magick compare -metric AE` reports 0 differing pixels against the old PNGs for both icons; a second render is byte-identical.
- The RGBA icon test writes a header-only PNG (the `png_bytes` helper), so `PYT` does not need ImageMagick.
- `render_icons` now runs `check_icons` after it writes, as `compose` runs `check_outputs`.

## Item 62 research

- Apple, "Improving code assessment by organizing tests into test plans" (https://developer.apple.com/documentation/xcode/organizing-tests-to-improve-feedback): a scheme can have more than one test plan, and one of them must be the default, which Xcode runs when no plan is given. Xcode skips an excluded test and gives no result for it. Use `XCTSkip` only when the platform or configuration is wrong for a test that the plan includes. Applied: the default `FitnessTimerWatch` plan excludes `WatchDoubleTapTests`, and a non-default `FitnessTimerWatchDevice` plan includes only that class.
- mullvad/mullvadvpn-app, `ios/TestPlans/MullvadVPNUITestsSmoke.xctestplan` (https://github.com/mullvad/mullvadvpn-app/blob/main/ios/TestPlans/MullvadVPNUITestsSmoke.xctestplan): one UI test target with a `selectedTests` array of `Class/test()` names, in a `TestPlans/` folder next to other plans of the same scheme. Its `MullvadVPNCI.xctestplan` excludes a suite with `skippedTests`. Applied: the device plan has one target with `selectedTests: ["WatchDoubleTapTests"]`.
- Ranchero-Software/NetNewsWire, `NetNewsWire-CI.xctestplan` (https://github.com/Ranchero-Software/NetNewsWire/blob/main/NetNewsWire-CI.xctestplan): the CI plan excludes a full XCTest class with `skippedTests: ["ScriptingTests"]`, which cannot run in CI. Applied: the same class-name form in the watch plan, as it already uses for `WatchStoreScreenshotTests`.

## Item 62 evidence

- Owner decision: keep the class and add a device-only test plan, not delete the class.
- `WatchDoubleTapTests` has no `XCTSkip`. `git grep XCTSkip FitnessTimerWatchUITests` finds nothing.
- The new plan copies `defaultOptions` and the `FitnessTimerWatchUITests` target reference (`CC35EB7193ACC32CFDE6669C`, from `project.pbxproj`) from `FitnessTimerWatch.xctestplan`. It sets `parallelizable: false`, because one paired watch runs it.
- `xcodebuild -showTestPlans -scheme FitnessTimerWatch` lists FitnessTimerWatch, FitnessTimerWatchStore and FitnessTimerWatchDevice. `FitnessTimerWatch` stays the default.
- `build-for-testing` on the watch verification simulator gave TEST BUILD SUCCEEDED with `-testPlan FitnessTimerWatch` and with `-testPlan FitnessTimerWatchDevice`. In the generated `.xctestrun` files, the watch plan has `SkipTestIdentifiers` `WatchDoubleTapTests` and `WatchStoreScreenshotTests`, and the device plan has `OnlyTestIdentifiers` `WatchDoubleTapTests`. So the next watch verification run must report 0 skipped tests (Section C had 4, all from this class). This pass did not run the watch tests, and the device plan did not run on a watch.
- `python3 -m json.tool` accepts both plans. `plutil -lint` rejects both, and also the unchanged plans, because it reads only property lists, not JSON.

## Section C gate

- 2026-11-02, branch `code-review-cleanup` at 2fdc4de. One complete run: `SIMULATOR_ID=2CA18573-9D71-42A3-AD12-277AA33103D9 WATCH_SIMULATOR_ID=07868512-1648-4CC5-B2E1-C8EC242BA565 Scripts/verify.sh` exited 0 in about 10:24 wall time (17:36:33 to 17:46:57 local). verify.sh booted both simulators itself. No fix commits were needed.
- SwiftFormat lint (0/112 files need formatting), SwiftLint strict (0 violations in 111 files), the Python script tests (118 tests, OK), Release builds and Debug build-for-testing for both schemes (BUILD SUCCEEDED twice and no `: warning:` lines in each scheme log) and the tools harness (207 tests in 29 suites) passed.
- FitnessTimer (iOS 27.2 verification simulator): passed, 274 of 274 tests by the xcresult summary, 0 skipped. Results: `.build/Results/Verification-20261102T223633Z-TshnMf/FitnessTimer.xcresult`; iOS finished at 17:42:40.
- FitnessTimerWatch (watch verification simulator): passed, 214 of 218 tests by the xcresult summary, 0 failures, 4 skipped. The 4 skips are the existing `WatchDoubleTapTests` skip ("The watchOS simulator does not deliver Double Tap to apps; run on a Series 9 or later"). Double Tap is not verified on a device. The watch again set the wall time (finished 17:46:57).
- The test totals are xcresult summary counts and are not directly comparable to the Section B per-framework counts.

## Item 63 evidence

- Read `FitnessTimerWidgets/WorkoutLiveActivity.swift` and `FitnessTimer/Domain/WorkoutActivityDisplay.swift`. The notes name only what the card draws: mode, phase with its countdown, time remaining, round, the Rest "next" line, Paused, and "Open FIT TMR to update".
- The "Fixes in this build" paragraph comes from `git log main..HEAD`: interruption handling, the watch completed-session fix, Health access asked once, and the spoken paused clock. Internal changes (for example the "go again" id) are not listed.
- `distribute.py` enforces no length limit; the file is 2814 characters, below the 4000-character TestFlight "What to Test" limit.

## Item 64 evidence

- Checked each doc against the current tree: `Configuration/FitnessTimer-Info.plist` (Health read nothing / share workout type, Live Activities, audio mode), `HealthWorkoutAccess.swift` (shares only `workoutType`, reads nothing), `PrivacyInfo.xcprivacy` (no collected data types), `Shared.xcconfig` (one `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` for every target), and `git log main` (the duration wheel merged on 2026-11-01 in ad9200f..21507cd).
- Preview counts were stale (30 iOS and 15 watch `#Preview` blocks against "25" and "12"), so the counts are gone.
- The `app-behavior.md` links now resolve from `docs/`: `../AGENTS.md`, `../plans/archive/initialize-fitness-timer/plan.md`, `research/timers.md`.
- The watch-finishes-first claim in `Scripts/verify.sh`, its test comment and README is now "the watch finishes last", from the Section B (iOS 7:04, watch 10:01) and Section C (iOS 6:07, watch 10:24) gates.
- `alarmkit.md` drops "foreground only" from its constraint cell, to match the features README row.
- Owner check: confirm that the README Privacy text (Health access asked once, nothing read or saved) matches the App Store privacy answers.

## Item 65 evidence

- Eight plans moved to `plans/archive/` with `git mv` in a50b26b: automatic-testflight, cloud-layout-assertions, duo-layout, local-distribution, parallel-verification, rest-work-cycle, setup-subtitle and watch-ui-redesign.
- Deviation from step 2: parallel-verification was not checked against faster-tests. Its open item (a real parallel native run) was ticked from the Section B and C gate runs (721de1d in 10:08, 2fdc4de in about 10:24; see the gate sections above).
- The rest-work-cycle device item was copied to `plans/active/live-activities/tasks.md` under "Now" before the move.
- `grep -rn 'plans/active/<moved plan>' --exclude-dir=.git .` finds no link to an old path.
- Plans that stay active: aquilon-cloud-watch, because its tasks.md says to keep it in place; cloud-distribution, code-review-cleanup, duration-picker, external-display, faster-tests, first-release, help-about, live-activities, native-xcode-project, store-assets and watch-double-tap, because each has open tasks or "Now" items.
- Step 6 is open for the owner. The untracked `plans/active/background-live-activity-review/` disappeared from disk during the task. Git never tracked it, so git cannot restore it. `tasks.md` keeps this as an open sub-item under item 65.
- Correction, 2026-11-02: the owner chose to delete the untracked `plans/active/background-live-activity-review/`, and it was deleted on purpose on 2026-11-02. It did not disappear by accident. Step 6 is closed; no recovery is necessary.

## Completeness sweep

- Built the list from `git diff main..HEAD`: deleted files (two Store schemes, `HapticFeedbackTests`, `HapticFeedbackPlayerTests`, `Scripts/render_icons.sh`, the per-target `XCUIApplication+CleanStore`, `StoreLanguage` and `XCTestCase+Capture` files) and the Swift/Python declarations, accessibility identifiers and launch arguments on main that are not at HEAD. Checked each with `git grep -w` at HEAD, outside `plans/archive` and this plan.
- Fixed as stale (6ef5e15): `plans/active/duration-picker/plan.md` (`invalidDuration`, `invalidRounds`, `durationOverflow`, `fieldValue`/`spokenValue`) and `plans/active/store-assets/plan.md` and `context.md` (`Scripts/render_icons.sh`, the Store schemes).
- Still correct: `FitnessTimerStore` / `FitnessTimerWatchStore` in the screenshot test comments, `Marketing/AppStore/README.md` and the project name the test plans, which still exist. `render_icons` in `Scripts/store_assets.py` is the current function. `restStartedAt`, `cue(from:to:)`, `PrimaryAction`, `workoutType` and `isMuted` name current code. Common words (`stage`, `working`, `scaled`, `frozen`, `Language` and others) are prose.
- Left as history: `plans/active/native-xcode-project/baseline.md` is the recorded "Baseline before native migration" inventory, so its old test and file names stay.
- No removed accessibility identifier (`access.continue`, `page.controls`, `preset.swipeRename`, `round.count`, `timer.summary`) or launch argument has a hit at HEAD.
- Item 64 review (ae89e3a): `silent-audio-keep-alive.md` line 11 and its constraint cell, two `alarmkit.md` body lines with "foreground only", and the README Privacy text now say "iPhone and iPad". The iPad claim comes from the code: `BackgroundAccessPrompt` and `HealthWorkoutAccess.isUndecided` check only `HKHealthStore.isHealthDataAvailable()` and the authorization status, and `TARGETED_DEVICE_FAMILY` is "1,2". Deviation: this was not confirmed on an iPad simulator, because this pass runs no xcodebuild. The README Lock Screen bullet, `docs/app-behavior.md` and the TestFlight notes still describe the iPhone only.
- Owner checks still open: confirm the README Privacy text, now with iPad, against the App Store privacy answers; confirm on an iPad simulator or device that the Health sheet shows, or record it as a code issue if the iPad sheet is not intended.

## Section D

- 2026-11-02, branch `code-review-cleanup` at 4642214. Section D items are done: 63 (TestFlight notes), 64 (stale documentation, with the ae89e3a review) and 65 (eight plans archived in a50b26b). The completeness sweep (6ef5e15) fixed the stale names in the duration-picker and store-assets plans. It found no removed identifier, launch argument or plan path that the current tree still names.
- Final checks, read and run only: SwiftFormat lint (0/112 files need formatting), SwiftLint strict (0 violations in 111 files), the Python script tests (118 tests, OK, with the TestFlight notes and string checks) and `swift test -Xswiftc -warnings-as-errors` (207 tests in 29 suites, passed). No fix was needed. This pass ran no verify.sh or xcodebuild; the last full native run is the Section C gate.
- `git status --short` is empty. The owner's untracked `plans/active/background-live-activity-review/` is not on disk (see the item 65 evidence).
- Not ticked in `tasks.md`: item 62 (Double Tap device-only test plan), an owner decision; the item 65 owner sub-item, recover the untracked folder from a backup or let it go. Closed 2026-11-02: commit 7d916bb ticks both. Item 62 is done (see the Item 62 evidence), and the owner deleted the folder on purpose, so no recovery is necessary.
- Manual checks still open from earlier sections: item 15, VoiceOver on a paused Lock Screen card; items 21 and 41, the Duo pose run needs Accessibility access; items 31 and 34, the preview canvases; item 44, a real phone-call interruption; item 57, a real `distribute.py` build. Owner checks from item 64 and the sweep: the README Privacy text against the App Store privacy answers, and the Health sheet on an iPad.

## Item 62 gate

- 2026-11-02, branch `code-review-cleanup` at 659f219. One run of the default watch plan, as `Scripts/verify.sh` runs it: `xcodebuild -scheme FitnessTimerWatch -testPlan FitnessTimerWatch` on Fitness Timer Watch Verification (07868512-1648-4CC5-B2E1-C8EC242BA565, watchOS 27.2), `CODE_SIGNING_ALLOWED=NO`, one parallel worker. It exited 0 in about 10:00 wall time (18:16:22 to 18:26:22 local). No fix commits were needed.
- xcresult summary (`.build/Results/item62-watch.xcresult`): result Passed, 214 of 214 tests passed (276 test runs with the parameterized cases), 0 failed, 0 skipped, 0 expected failures. The 4 skipped tests of the Section C gate are gone, because the default plan now excludes `WatchDoubleTapTests`.
- SwiftFormat lint (0/112 files need formatting), SwiftLint strict (0 violations in 111 files) and the Python script tests (118 tests, OK) passed.
- This run did not use verify.sh, the iOS scheme or the `FitnessTimerWatchDevice` plan. The device plan still needs a paired physical watch.

## History squash (2026-11-02)

- The owner chose to squash the item 45 pair before the merge. `87dfb8e` (it deleted only one test file) and `59dc99e` are now one commit, `8bbe91f`. The tree at the branch tip did not change (`git diff` against the old tip is empty).
- Every later commit got a new SHA. The SHAs cited in this log and in `plans/archive/parallel-verification/tasks.md` now name the new commits. A backup branch `backup/code-review-cleanup-presquash` keeps the old history until the merge is accepted.

## Final checks on main (2026-11-03)

- Full gate on main (`b547f6d`, then doc-only commits): `SIMULATOR_ID=2CA18573-… WATCH_SIMULATOR_ID=07868512-… Scripts/verify.sh` exited 0. iPhone: 274 passed, 0 failed, 0 skipped. Watch: 214 passed, 0 failed, 0 skipped. Results: `.build/Results/Verification-20261103T124441Z-BfhiNp/`.
- Privacy: the README text agrees with the published App Privacy answer "Data Not Collected" (nothing leaves the device; nothing is read from Health). The privacy policy had no Health section, so `c7fa5cc` adds one. The live page must be deployed again.
- iPad: on a new iPad Pro 11-inch (M5) simulator with iOS 27.2, the Debug app shows the Health launch sheet at first launch. Follow-up: the sheet text and `NSHealthUpdateUsageDescription` say "while your iPhone is locked" on iPad too.

## Preview canvases (2026-11-03)

- Rendered every preview through Xcode's MCP bridge (`xcrun mcpbridge`, tool `RenderPreview`) with Xcode 27.2 and the project open: 30 iPhone previews (`TimerPreviews.swift`, iPhone 18 Pro, iOS 27.2) and 15 watch previews (`WatchPreviews.swift`, watchOS 27.2). All rendered with no errors.
- iPhone: setup, lead-in, EMOM, AMRAP, Rest, Intervals work and recovery, Paused, Complete, the TV views, the window sizes, Presets, Help and Privacy (English and Japanese), accessibility text and the duration wheels look as designed. The AMRAP counter matches `Marketing/AppStore/iphone-6.9/03-amrap.png`. The TV lead-in is light text on black (the item 31 change); no preview shows the Intervals lead-in on the TV.
- Watch: each preview shows the expected state, including the 3-second lead-in (for example "Work" at 10 s shows 0:23 and "EMOM" at 201 s shows Round 4/10 with 0:42).
- Tool limit: in batch runs, `RenderPreview` sometimes returned the snapshot of an earlier preview and a lagging `displayName`. Single renders, and an interactive render on the 46mm watch for "Edit intervals", gave the correct images.
- The shared preview adapters (`PreviewSupport.swift`) are no-ops for cues, haptics and the idle timer.
