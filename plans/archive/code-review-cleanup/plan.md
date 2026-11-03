# Code review plan: FIT TMR

## Summary

- **Code to delete.** About 700 to 900 lines can go, in production code, tests and config. Examples:
  - dead `try?` paths and the "Fix the setup to save it." UI branch;
  - overflow checks that cannot fail;
  - the `onHeld` callback, `TimerSession.stopAudio` and `beginBackgroundRun`;
  - the unused `PrimaryAction` cases and the Duration `cue` overload;
  - six duplicate test doubles and four duplicate preview classes;
  - about 45 C/ObjC/Metal build settings, two Store schemes, and duplicate CFBundle keys;
  - redundant tests, and dead manifest flags in `distribute.py`.
- **Code to simplify.** Six views repeat the same rules: the "Paused or phase" title, the "MODE · summary" caption, the field text and limit rules, the 3-second lead-in, and the "Done" title. Move each rule to one tested place in the domain.
- **DI changes.**
  - Parse launch arguments once, into a portable `LaunchOptions`.
  - Make `AudioCuePlayer` handle audio interruptions itself. This deletes three observers and `stopAudio`.
  - Inject a base clock into `FrozenTimerClock`.
  - Inject the audio hold, the notification center and the session starter into `WorkoutKeepAlive`.
- **Test gaps to close.**
  - `WorkoutKeepAlive` has no tests.
  - Interruption handling has no test.
  - The "mute stops audio" test passes even when mute does nothing.
  - The string scanner misses multi-line literals.
  - The verify.sh simulator-name path has no test.
  - Distribution never checks the embedded `.widgets` extension.
  - `tester_notes` and the successful upload path have no test.
  - The committed icons and WAVs have no guard.
- **Bugs to fix.**
  - Watch: a completed session shows up on the next mode's screen (item 47).
  - `WorkoutKeepAlive` asks for Health access a second time, even when `-skipBackgroundAccessPrompt` is set (item 10).
  - The paused Live Activity clock has no VoiceOver label (item 15).
  - `AppStoreAPI` loses the HTTP status when the error body is not JSON (item 60).
- **UI-test ergonomics.**
  - Share one `UITestSupport/` folder between the two UI-test targets.
  - Add `hapticHardware:` and `elapsed:` parameters. They replace 24 hand-written launch arguments.
  - Add one `waitForPhase` helper (about 25 copies today).
  - Use `reach` and `reveal` in place of 21 single-swipe loops.
- **Owner decisions.**
  - `WatchDoubleTapTests` skips on every run. Choose a device-only test plan or delete the class.
  - The untracked `plans/active/background-live-activity-review/` folder contradicts the shipped design. Choose to archive it or delete it.

**Working rules for every item.**
- Follow AGENTS.md.
- For each item that adds behavior, first study three comparable implementations. Record the sources in `plans/archive/code-review-cleanup/context.md` (new).
- Write the RED test, run it, and confirm the failure.
- Every commit must compile, pass all tests and have zero warnings.
- Run `swiftformat --lint .` and `swiftlint lint --strict` before each commit.
- Do not run the full `Scripts/verify.sh` after each item. Run it once after each section.

**Command aliases used below.**
- `XB_IOS` means `xcodebuild test -project FitnessTimer.xcodeproj -scheme FitnessTimer -testPlan FitnessTimer -destination "platform=iOS Simulator,name=iPhone 17 Pro" CODE_SIGNING_ALLOWED=NO`
- `XB_WATCH` means the same command with `-scheme FitnessTimerWatch -testPlan FitnessTimerWatch -destination "platform=watchOS Simulator,name=Apple Watch Series 12 (42mm)"`
- `SWT` means `swift test -Xswiftc -warnings-as-errors`
- `PYT` means `python3 -m unittest discover -s Scripts/tests`

## Work items

### A. Deletions

**1. Delete redundant unit tests**
- Inspect: `FitnessTimerTests/HapticFeedbackTests.swift`, `FeedbackEmailTests.swift`, `LocalizationTests.swift`, `WorkoutPresentationTests.swift`, `TimerEngineTests.swift:36`, `FitnessTimer/Domain/TimerReadout.swift:48-55`.
- Change: the same test files, plus `TimerReadout.swift`.
- Steps:
  1. Delete `HapticFeedbackTests.swift`. `TimerSessionHapticsTests` covers all three mappings.
  2. Delete `versionLineCombinesVersionAndBuild` (FeedbackEmailTests.swift:23-25).
  3. Delete `everyModeSubtitleAndFieldHasSpanishText` (LocalizationTests.swift:16-22).
  4. Remove `private` from the four prompt statics in `TimerReadout.swift:48-55`.
  5. Append the four statics to `resources` in `everyLanguageTranslatesModesFieldsPhasesAndPrompts`.
  6. Delete `plusAndMinusLeaveAnOffStepDraftOnTheStepGrid` (WorkoutPresentationTests.swift:147-155).
  7. Delete lines 161-162 of the same file. Keep `editorEnforcesStepperBounds`.
  8. Change `singleCountdownFinishesAtZero(mode:)` into a plain `amrapFinishesAtZero()`. Keep `throws`.
- Test: no new test. Coverage stays the same, and the prompt check grows.
- Verify: `SWT`.
- Risk: none.
- Sources: domain-small-4, domain-small-6, domain-small-7, domain-workout-7, timing-tests-11.

**2. Replace the duplicate test doubles in the clock tests**
- Inspect: `FrozenTimerClockTests.swift:27-28,45-61`, `ScaledTimerClockTests.swift:37-38,62-78`, `SessionFixture.swift:48-102`.
- Change: the two clock test files.
- Steps:
  1. Delete the six private no-op classes.
  2. Build the session directly: `TimerSession(clock: clock, cues: RecordingCuePlayer(), haptics: RecordingHapticPlayer(), screen: RecordingScreenController(), store: InMemoryWorkoutStore())`.
  3. Do not change the type of `SessionFixture.clock`.
- Test: no new test. This is a test-only change.
- Verify: `SWT --filter 'ScaledTimerClock|FrozenTimerClock'`.
- Risk: none.
- Sources: timing-10, timing-tests-5, testing-1, deadcode-11.

**3. Move the test-only `cue(from: Duration?, to:)` overload into the test target**
- Inspect: `TimerEngine.swift:82-84`, and `rg '\.cue\(from'`.
- Change: `TimerEngine.swift`. Add `FitnessTimerTests/TimerEngine+Elapsed.swift` (new).
- Steps:
  1. Delete the overload from `TimerEngine.swift`.
  2. Paste the overload as an extension in the new test file.
  3. Do not change the call sites.
- Test: no new test. The existing engine, readout and isolation tests must compile.
- Verify: `SWT`.
- Risk: none.
- Sources: timing-8, timing-tests-3.

**4. Remove dead state from TimerSession**
- Inspect: `TimerSession.swift:37,70-77,100,106-113,119,125,153,165-185,198-206,240-255`.
- Change: `TimerSession.swift`.
- Steps:
  1. Delete `beginBackgroundRun()`. Call `background.begin()` at lines 77 and 100.
  2. Move its doc comment to the call in `start()`.
  3. Add `private var keepsUpdating: Bool`, which is `status == .running && (isForeground || background.isRunning)`.
  4. Use `keepsUpdating` at lines 119 and 204.
  5. Replace `previousElapsed` with `private var reconciledSnapshot: TimerSnapshot?`.
  6. In reconcile, write `let previous = reconciledSnapshot`, then set `reconciledSnapshot = next` after the cue.
  7. Add `private func clearProgress()` and call it from `start()` and `reset()`.
- Test: no new test. TimerSession*Tests cover the first-cue path and the no-replay path.
- Verify: `SWT --filter TimerSession`.
- Risk: low.
- Sources: timing-4, timing-5, timing-tests-2, timing-tests-7, di-5, dup-17, deadcode-17.

**5. Reduce `ShownActivity.phase` to the phase index and the pause flag**
- Change: `TimerSession.swift:244-255`, `TimerSessionActivityTests.swift`.
- Steps:
  1. First add a Rest-mode test: startRest, let the rest end, then startRest again. Expect one show for each flip. It passes today.
  2. Change the case to `case phase(index: Int, isPaused: Bool)`.
- Test: the new Rest-mode flip test must pass before and after the change.
- Verify: `SWT --filter TimerSessionActivity`.
- Risk: low. The change depends on phaseIndex being unique for each phase.
- Sources: timing-6.

**6. Remove dead mode branches and the `seconds(_:)` helper from TimerEngine**
- Change: `TimerEngine.swift:61-134`.
- Steps:
  1. Rewrite `activeSnapshot` without mode checks, as timing-1 shows. EMOM indices become 0, 2, 4. This is safe.
  2. Delete `seconds(_:)`.
  3. Use `Duration / Duration` at lines 66, 108 and 128.
- Test: no new test. This is a pure refactor under TimerEngineTests, TimerReadoutTests and TimerSessionActivityTests.
- Verify: `SWT`.
- Risk: low.
- Sources: timing-1, timing-2.

**7. Remove small unused API in the domain and persistence code**
- Inspect: `WorkoutPreset.swift:30,50-56,86,104-116`, `WorkoutStore.swift:11-13`, `WorkoutLibrary.swift:31-36`.
- Change: those files, plus `PresetsView.swift:80`, `TimerPreviews.swift:181-182` and `WorkoutStoreTests.swift:36,93`.
- Steps:
  1. Make the preset init `fileprivate` and delete `make`.
  2. Make `validatedName` and `availableName` `fileprivate`.
  3. Delete `WorkoutStoreKey.allCases`. Put an inline key array in the test.
  4. Make `savePreset` return nothing and delete the `_ =` at its callers.
  5. In the test, find the saved preset with `#require(library.presets.all.first { $0.name == "Tabata" })`.
- Test: no new test.
- Verify: `SWT --filter 'WorkoutPreset|WorkoutStore|WorkoutLibrary'`.
- Risk: none.
- Sources: domain-workout-6, persistence-app-2, persistence-app-3.

**8. Delete the unused `PrimaryAction` cases**
- Change: `Domain/PrimaryAction.swift`, `WatchRunningView.swift:112-144`, `PrimaryActionTests.swift`.
- Steps:
  1. RED: change the tests to expect `nil` for `.ready` and `.completed`, and `.togglePause` for preparing, paused and work.
  2. Delete `.start` and `.reset`.
  3. Merge `.pause` and `.resume` into `.togglePause`.
  4. Change line 144 to `primary == .togglePause`.
  5. Update the doc comment.
- Test: the changed PrimaryActionTests.
- Verify: `SWT --filter PrimaryAction`.
- Risk: none.
- Sources: watch-app-4, dup-14.

**9. Remove `throws` from `CuePlaying.play`**
- Change: `TimerDependencies.swift:25`, `AudioCuePlayer.swift:135`, `TimerSession.swift:184`, `SessionFixture.swift`, `TimerSessionTests.swift:189-198`, `AudioCuePlayerTests.swift`.
- Steps:
  1. Remove `throws` from the protocol.
  2. Delete `_ = try asset.url`.
  3. Change `try? cues.play` to `cues.play`.
  4. Delete `shouldFail` and `audioFailurePreservesVisualTiming`.
  5. Remove each `try` that is no longer needed, or the build gives a warning.
- Test: no new test. `SoundAssetTests` and `aFailedCueDoesNotSilenceTheNextOne` keep the coverage.
- Verify: `SWT`, then `XB_IOS -only-testing:FitnessTimerTests/AudioCuePlayerTests`.
- Risk: low.
- Sources: services-4.

**10. Delete the second Health authorization request from WorkoutKeepAlive**
- Inspect: `WorkoutKeepAlive.swift:11-13,19-25,39-112`, `HealthWorkoutAccess.swift:18-31`, `BackgroundAccessSheet.swift:41`.
- Change: `WorkoutKeepAlive.swift`.
- Steps:
  1. Delete lines 86-92.
  2. Delete `generation`, `run` and the `guard run == generation`.
  3. Make `startWorkoutSession()` synchronous and give it no parameter.
  4. Call it directly from `begin()`.
  5. Keep the `isHealthDataAvailable` guard and the `.sharingAuthorized` guard.
  6. Change the doc comment: the bridge covers the moment the app leaves the screen.
- Test: no unit seam exists yet. Item 54 adds the tests.
- Verify:
  - Run `XB_IOS -only-testing:FitnessTimerUITests/CueControlTests` once on an erased simulator, and confirm that no Health sheet appears.
  - Run `grep -rn requestAuthorization FitnessTimer`. It must show only one hit.
- Risk: low. Production always decides access on the launch sheet first.
- Sources: services-1, deadcode-1, di-1, dup-7.

**11. Make `WorkoutDraft.configuration` non-throwing and delete the dead fallbacks**
- Inspect: `WorkoutConfiguration.swift:56-106`, `WorkoutDraft.swift:3,15-49,171-180`, and the 7 `try? draft.configuration()` sites (verified).
- Change:
  - `WorkoutConfiguration.swift`, `WorkoutDraft.swift`.
  - `WorkoutSetupView.swift:40,48,77,165,177`, `WorkoutView.swift:44`, `FoldedSessionSummary.swift:10,20`.
  - `WatchTimerRootView.swift:75,83,100`, `PresetsView.swift:7-8,24,67,76,79`.
  - `Localizable.xcstrings` (delete the "Fix the setup to save it." entry), `docs/research/features/presets.md:29`.
  - `WorkoutPresentationTests.swift:9,18,57,181,191`, `TimerIsolationTests.swift:31`.
- Steps:
  1. RED: add a test that is parameterized over `WorkoutMode.allCases`. Set every field to its `range.lowerBound`, then to its `upperBound`. Expect `draft.configuration == try WorkoutConfiguration(mode:workSeconds:restSeconds:rounds:)`. The test fails to compile.
  2. Move the effective-value math and the total into one internal non-throwing `init(inRangeMode:work:rest:rounds:)`. The throwing init validates and then delegates to it. Do not copy the math, and do not use `try!`.
  3. Add `var configuration` to WorkoutDraft. It calls the new init.
  4. Delete `WorkoutDraft.summary` and `WorkoutDraft.fields`. Callers use `draft.configuration.summary()` and `draft.mode.fields`.
  5. Make `PresetsView.current` non-optional.
  6. Delete `.disabled`, the nil footer and the `.map`/`if let` branches.
  7. Delete `FoldedSessionSummary.mode`.
- Test: the RED test from step 1.
- Verify: `SWT`, then `PYT`.
- Risk: low.
- Sources: domain-workout-2, features-setup-1, features-running-10, dup-11, deadcode-4.

**12. Validate field ranges in the throwing init and delete the overflow code**
- Depends on item 11.
- Change: `WorkoutConfiguration.swift:72-134`, `WorkoutConfigurationTests.swift`, `TimerEngineTests.swift:26,70`, `WorkoutPresentationTests.swift:14`.
- Steps:
  1. RED: `#expect(throws: ConfigurationError.outOfRange)` for `rounds: 100` and for `workSeconds: 4`.
  2. Reduce ConfigurationError to the payload-free case `outOfRange`.
  3. Validate with `field.range(for:)`.
  4. Delete lines 83-92 (the overflow code).
  5. Make `init(from:)` decode the values and call the throwing init. Delete the `values` loop.
  6. Change the out-of-range test fixtures to in-range values.
  7. Rewrite or delete `shortIntervalsOnlyCountAvailableSeconds`. It cannot be reached now.
- Test: the RED test from step 1.
- Verify: `SWT --filter 'WorkoutConfiguration|WorkoutPresentation|TimerEngine'`.
- Risk: low.
- Sources: domain-workout-1.

**13. Remove unused view plumbing**
- Change: `TimerRootView.swift:5,15-19`, `WorkoutView.swift:5,7,12-17,73,78,98-109,143`, `WorkoutSetupView.swift:5,7,124,133`, `BackgroundAccessSheet.swift:6,30`, `RunningWorkoutView.swift:4,214`, `FoldedSessionSummary.swift:6`, `WorkoutControls.swift:33`, `PresetsView.swift:196`, `DurationWheel.swift:19`, `WatchControlsView.swift:4,32`, `WatchRunningView.swift:4`, `WatchTimerRootView.swift:5,50`.
- Steps:
  1. Delete the `selectMode` closure. Call `library.select(mode)` in WorkoutSetupView.
  2. Change each `@Bindable var session` to `let`. Keep `@Bindable accessPrompt`.
  3. Bind `case let .preparing(count)` and use `count`.
  4. Delete the unused `dynamicTypeSize`.
  5. Delete these unused accessibility identifiers: `access.continue`, `page.controls`, `round.count`, `timer.summary`, `preset.swipeRename`, `setup.<field>.value`.
- Test: no new test.
- Verify: `XB_IOS -only-testing:FitnessTimerUITests/PresetTests -only-testing:FitnessTimerUITests/LaunchTests`, then a watch build.
- Risk: low.
- Sources: features-running-1, features-running-9, features-running-11, features-running-12, features-misc-widgets-1, deadcode-5, deadcode-13.

**14. Stop compiling iPhone-only files into the watch**
- Change: `project.pbxproj`. Make the change in Xcode 27.2. Also change `TimerDependencies.swift:60-74` and `BackgroundAccessPrompt.swift`.
- Steps:
  1. Move `BackgroundAccess` and `NoBackgroundAccess` into `BackgroundAccessPrompt.swift`.
  2. Fix the comment: it is for UI tests and previews.
  3. Add these files to the watch membership exceptions: `Domain/SegmentWidths.swift`, `Domain/TimerDisplayMetrics.swift`, `Features/WorkoutControls.swift`, `Timing/BackgroundAccessPrompt.swift`.
- Test: no new test.
- Verify: watch Debug and Release builds, then `SWT`.
- Risk: low.
- Sources: domain-small-9, deadcode-9, timing-11.

**15. Simplify ActivityClock and add the paused spoken label**
- Change: `FitnessTimerWidgets/WorkoutLiveActivity.swift:192-205`.
- Steps:
  1. Change the paused case to `if let pausedAt { … }`.
  2. Remove the unused `pauseTime`, the `?? .now` and the four `.monospacedDigit()` calls.
  3. Compute `seconds` once.
  4. Add `.accessibilityLabel(ClockText.spoken(seconds: seconds))`.
- Test: no unit seam exists. `ClockText.spoken` is already tested.
- Verify: a widget build, then Accessibility Inspector on a paused Lock Screen card.
- Risk: low.
- Sources: features-misc-widgets-2, features-misc-widgets-3.

**16. Delete `unsafeFlags` and `.defaultIsolation(nil)` from Package.swift**
- Change: `Package.swift:5,9`.
- Test: no new test.
- Verify: `swift build --build-tests -Xswiftc -warnings-as-errors`, then `SWT`.
- Risk: a bare `swift test` no longer stops on warnings. The scripts and CI still pass the flag.
- Sources: persistence-app-1.

**17. Delete build settings that do nothing**
- Change: `Configuration/Shared.xcconfig`, `Debug.xcconfig`, `Release.xcconfig`, the three Info.plists and `project.pbxproj`. Make the pbxproj change in Xcode.
- Steps:
  1. Save the `xcodebuild -showBuildSettings` output and the built Info.plists for the Release app, the watch app and the appex.
  2. Delete the C/ObjC/Metal settings. Keep `CLANG_ENABLE_MODULES`, `CLANG_ENABLE_EXPLICIT_MODULES`, every `SWIFT_*` setting and `SWIFT_ACTIVE_COMPILATION_CONDITIONS`.
  3. Delete `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`.
  4. Delete the eight generated CFBundle* keys from each plist.
  5. Move the widget display name to `INFOPLIST_KEY_CFBundleDisplayName`.
  6. Delete `BUNDLE_LOADER` from the UI-test targets.
  7. Delete `SKIP_INSTALL` from the watch test targets.
  8. Delete `CODE_SIGN_IDENTITY`.
  9. Delete the empty widget Frameworks phase.
  10. Do not touch `TargetAttributes`.
- Test: no new test.
- Verify:
  - Diff the saved settings and the plists. They must be identical, except for the deleted keys.
  - Build for testing on both schemes.
  - Make one signed archive before the next release.
- Risk: medium (signing). The archive check covers it.
- Sources: project-config-3, project-config-4, project-config-5, project-config-6 (a, b, c, e).

**18. Delete the two Store schemes**
- Change:
  - `xcschemes/FitnessTimerStore.xcscheme` and `xcschemes/FitnessTimerWatchStore.xcscheme` (delete both).
  - The FitnessTimer and FitnessTimerWatch schemes (add the Store plans as non-default plans, in Xcode).
  - `Scripts/store_screenshots.sh:33,45,66-67,76-79`.
  - `Marketing/AppStore/README.md:90`.
  - The doc comments at `StoreScreenshotTests.swift:6` and `WatchStoreScreenshotTests.swift:4`.
- Test: no new test.
- Verify:
  - `xcodebuild -list` shows only 2 schemes.
  - Run `PYT`.
  - Run `STORE_DEVICES=iphone STORE_LANGUAGES=en Scripts/store_screenshots.sh` once, then the same with `STORE_DEVICES=watch`.
  - Make sure that the Cloud Test action still uses the default plans.
- Risk: medium.
- Sources: project-config-1.

**19. Remove redundant lint and ignore configuration**
- Change: `.gitignore` lines 2, 3, 7, 9 and 10; `.swiftformat`; `.swiftlint.yml`.
- Steps:
  1. In `.swiftformat`, delete `--indent 4` and `--self remove`, and set `--exclude .build`.
  2. In `.swiftlint.yml`, add `FitnessTimerWidgets` to `included:` and delete `reporter: xcode`.
- Test: no new test.
- Verify:
  - `git status --ignored --porcelain` shows the same ignored paths before and after.
  - `swiftformat --lint .` passes.
  - `swiftlint lint --strict` reports 0 violations.
- Risk: none.
- Sources: scripts-verify-build-5, scripts-verify-build-6.

**20. Delete dead parts of the release and store scripts**
- Change: `Scripts/distribute.py` (lines 47-49, 89-90, 99, 209, 217-226, 244), `Scripts/tests/test_distribute.py`, `Scripts/store_assets.py` (lines 4-5, 87, 424, 428, 450-451, 459-464), `Scripts/store_listings.py:11`.
- Steps:
  1. Delete the archive-stage bundle checks.
  2. Replace the `verification` dict and `bundle_verified` with `verification_log_sha256`. Update `load_manifest` and the tests.
  3. Change `digest()` to `hashlib.sha256(Path(path).read_bytes()).hexdigest()`.
  4. Delete the `check` subcommand.
  5. Delete the listing `"name"` field.
  6. Delete the `write_listings` call in `compose`.
  7. Fix the module docstring.
- Test: update the existing tests. `test_committed_listing_files_match_the_generator` pins the listing output.
- Verify: `PYT`.
- Risk: old manifests no longer load. No backward compatibility is needed.
- Sources: scripts-release-2, scripts-release-3, scripts-release-11, deadcode-18, scripts-store-1, scripts-store-7, scripts-store-8.

**21. Delete duplicate UI tests and unused helper parameters**
- Change: `SpanishLocalizationTests.swift`, `LanguageLayoutTests.swift`, `StoreScreenshotTests.swift`, `PhaseAccessibilityTests.swift:4-6`, `LaunchTests.swift:108`, `PoseLayoutTests.swift:21,25`, `PresetTests.swift:75-76,107-116`, `LayoutAssertions.swift:55-70`, `WatchStoreScreenshotTests.swift`, `XCTestCase+Capture.swift` (delete).
- Steps:
  1. Replace `SpanishModeLayoutTests` and `SpanishAccessibilityLayoutTests` with `exerciseModes(spanish)` and `exerciseAccessibilitySizes(spanish)`.
  2. Move the `subtitle.frame.height > 20` check into the shared helper.
  3. Delete `SpanishLocalizationTestCase`.
  4. Delete `testDuoEmom`, `testDuoAmrap` and `testDuoIntervals`. Run the phone tests on the Duo and use `isDuo ? "duo-…"` for the attachment ids.
  5. Change `store(_:_:)` to `store(_ id:)`.
  6. Delete the English phase test. Make `LaunchTests:108` check the exact value `"Paused"`.
  7. Delete the unused `pose` parameter.
  8. In `rotateAndWaitForLayout`, add `orientation.isLandscape == (frame.width > frame.height)`.
  9. Delete `waitForStableFrame` and `waitForStableLayout`.
  10. Move `capture` into `WatchStoreScreenshotTests` as a private method.
- Test: no new test.
- Verify:
  - `XB_IOS -only-testing:` for the touched classes, on iPhone and on iPad.
  - `PYT` (the store attachment names must stay the same).
  - One `STORE_DEVICES=duo STORE_LANGUAGES=en` run.
- Risk: the stricter Spanish checks can find a real line wrap. If they do, fix the layout. Do not weaken the test.
- Sources: ui-tests-a-1, ui-tests-a-6, ui-tests-b-1, ui-tests-b-2, ui-tests-b-3, ui-tests-b-6, watch-ui-tests-8.

### B. Simplifications

**22. Name the lead-in once and put the phase length on the snapshot**
- Change: `TimerEngine.swift`, `WorkoutActivityState.swift:44,60-67`, `WorkoutConfiguration.swift`, the dots in `WorkoutView.swift`.
- Steps:
  1. RED: add a TimerEngineTests case for `phaseLength`. Expect preparing 3 s, EMOM work 60 s, intervals rest 30 s, Rest-mode work nil, Rest-mode rest 90 s and completed nil.
  2. Add `static let leadInSeconds = 3` and `static let leadIn`.
  3. Add `phaseLength: Duration?` to the snapshot, and set it in all four constructors and in `ready`.
  4. Delete `length(of:in:)`.
  5. Do not change the countdown range `1 ... 3`.
- Test: the RED test from step 1.
- Verify: `SWT`.
- Risk: low.
- Sources: timing-3, dup-15.

**23. Use one "Paused or phase" title, one "Done" title and one round line**
- Change:
  - `TimerEngine.swift`: add `TimerPhase.title(isPaused:)` and `TimerPhase.finished`, both with `bundle: .catalog`.
  - `WorkoutStage.swift:58,61`: add `RoundSubtitle.roundLine`.
  - `WorkoutActivityDisplay.swift:72-75,106`.
  - The 6 view ternaries (verified), and `finish.title` at `WorkoutView:134`, `ExternalTimerView:98` and `WatchTimerRootView:112`.
  - `ExternalTimerView:47`: use `TimerPhase.ready.title`.
- Steps:
  1. RED in LocalizationTests: `title(isPaused: true)` resolves to "Paused" in English and Spanish. `title(isPaused: false) == title`. `finished` resolves to "Done".
  2. Add the new API and replace every copy.
- Test: the RED test from step 1.
- Verify: `SWT`, `PYT`, then `XB_IOS -only-testing:FitnessTimerUITests/PausedRotationTests`.
- Risk: low. The catalog keys do not change.
- Sources: dup-8, domain-workout-5, features-running-2, deadcode-7, domain-small-2 (title part).

**24. Make TimerReadout own the lead-in digits, the time label and the progress rule**
- Change: `TimerReadout.swift`, `WorkoutDraft.swift` (add `WorkoutMode.isOpenWork(_:)`), `TimerDisplay.swift:29-57`, `WatchRunningView.swift:63-89,125`, `RunningWorkoutView.swift:41,42,153`, `TimerReadoutTests.swift`.
- Steps:
  1. RED, with an explicit locale: a preparing snapshot at 1 s gives `"2"` and `"2 seconds"`. Rest-mode work gives timeLabel "Work elapsed" and `showsProgress` false. EMOM work gives "Time remaining" and true.
  2. Add a first branch for `.preparing`.
  3. Add `timeLabel` and `showsProgress` (false while preparing).
  4. Delete the watch ternaries, and TimerDisplay `timeLabel` and `showsProgress`.
  5. Write `let readout = readout` once in `body`.
- Test: the RED test from step 1.
- Verify: `SWT`, then `XB_WATCH -only-testing:FitnessTimerWatchUITests/WatchCountdownTests`.
- Risk: low.
- Sources: domain-small-1, watch-app-3, features-running-5, dup-9.

**25. Build the "MODE · summary" caption once**
- Change: `WorkoutDraft.swift` (add `WorkoutConfiguration.caption(locale:)`, which sets `title.locale`), `WorkoutView.swift:159-162`, `ExternalTimerView.swift:113` (keep `.uppercased()`), `PresetsView.swift:68,204-205`.
- Steps:
  1. RED: `defaults(for: .emom).caption(locale: english) == "EMOM · 10 × 1:00"`, and the same for AMRAP.
  2. Add a non-English case only after you read the value from the catalog.
  3. Do not change the default preset name at `PresetsView.swift:76`.
- Test: the RED test from step 1.
- Verify: `SWT`, then `XB_IOS -only-testing:FitnessTimerUITests/PresetTests`.
- Risk: low.
- Sources: domain-workout-3, features-setup-2, features-running-4, dup-13.

**26. Move the field text, the spoken value and the ± limit rule into the domain**
- Change: `WorkoutDraft.swift`, `WatchFieldEditor.swift:17-25,58,68`, `WatchTimerRootView.swift:90,95`, `WorkoutSetupView.swift:208-231`, `DurationWheel.swift:13,18`.
- Steps:
  1. RED: `WorkoutField.work.text(75, locale: english) == "1:15"`, and `rounds.text(12) == "12"`.
  2. The `spokenText` expectation comes from `ClockText.spoken` with an explicit locale.
  3. Rounds use `value.formatted(.number.locale(locale))`.
  4. `canAdjust(.work, -1)` is false at 5 s. `canAdjust(.rounds, +1)` is false at 99.
  5. Add `WorkoutField.text/spokenText` and `WorkoutDraft.canAdjust(_:direction:)`, which returns `stepped != value`.
  6. Delete the view copies.
- Test: the RED test from step 1.
- Verify: `SWT`, then `XB_WATCH -only-testing:FitnessTimerWatchUITests/WatchIntervalEditorTests`.
- Risk: low.
- Sources: domain-small-3, features-setup-3, features-setup-4, watch-app-2, dup-10, deadcode-6.

**27. Make DurationWheel bind the draft**
- Change: `WorkoutDraft.swift` (add `setMinutes` and `setSeconds`), `DurationWheel.swift`, `WorkoutSetupView.swift:240-241`, `TimerPreviews.swift:199-221`.
- Steps:
  1. RED: rest at 63 s, then `setMinutes(0)`, gives 5. `setSeconds(30)` at 1 min gives 90. AMRAP `setMinutes(60)` with 34 s gives 3600.
  2. The rounds Picker also binds through the draft.
  3. Delete the two extra clamps.
- Test: the RED test from step 1.
- Verify: `SWT`, then `XB_IOS -only-testing:FitnessTimerUITests/DurationWheelTests`.
- Risk: low.
- Sources: features-setup-5.

**28. Use one IconButton**
- Change: `WorkoutControls.swift:54-65`, `WorkoutSetupView.swift:104-116`.
- Steps:
  1. Add `IconButton(systemImage:ink:action:)`. `ink` defaults to chalk.
  2. Delete `toolbarButton` and `cueButton`.
- Test: no new test.
- Verify: `XB_IOS -only-testing:FitnessTimerUITests/SetupLayoutTests`.
- Risk: low.
- Sources: features-setup-6, dup-12, deadcode-8.

**29. Give WorkoutButtonStyle `.filled` and `.outlined` factories**
- Change: `WorkoutControls.swift` and its 8 call sites.
- Steps:
  1. Use `private let fill: Color?`.
  2. Add `static func filled(_:ink:compact:)` and `static func outlined(_:compact:)`.
  3. Do not put a default argument on an enum case. It causes a MainActor default-isolation risk.
- Test: no new test.
- Verify: an iOS build, then `XB_IOS -only-testing:FitnessTimerUITests/LaunchTests`.
- Risk: low.
- Sources: features-setup-7.

**30. Derive PhaseTint and WorkoutStage from the phase**
- Change: `WorkoutStage.swift:19-41`, `WorkoutActivityState.swift:57`, `ExternalTimerView.swift:10,34`, `WorkoutView.swift:21,71`, `WorkoutStageTests.swift`, `TimerSessionTests.swift`.
- Steps:
  1. RED: rewrite the stage and tint tests as nonisolated tests on snapshots.
  2. Add an invariant test: `(status == .ready) == (phase == .ready)`, and the same for `.completed`, after start, pause, completion and reset.
  3. Change the inits to `PhaseTint(mode:phase:)` and `WorkoutStage(snapshot:)`.
- Test: the RED tests from steps 1 and 2.
- Verify: `SWT --filter 'WorkoutStage|TimerSession'`.
- Risk: low. The invariant test guards the assumption.
- Sources: domain-workout-4.

**31. Compute the wide layout once and use PhaseTint for the ink**
- Depends on item 30.
- Change: `WorkoutView.swift:82-83`, `WorkoutSetupView.swift:19`, `TimerDisplay.swift:21-36`, `RunningWorkoutView.swift:21-23,181`.
- Steps:
  1. Pass `isWide` to WorkoutSetupView.
  2. Set `ink = TimerTheme.ink(tint)`.
  3. Set the clock color to `tint != .neutral ? ink : …`.
  4. Set the pause ink to `tint == .neutral ? background : chalk`.
  5. Keep `isIntervals` where it is still used.
- Test: no new test. PhaseTint is already tested.
- Verify: `XB_IOS -only-testing:FitnessTimerUITests/SetupLayoutTests`, then check the Intervals previews.
- Risk: low.
- Sources: features-setup-8, features-running-7.

**32. Make WorkoutProgress carry a TimerEngine**
- Change: `TimerSession.swift` (`private(set) var engine`, plus a computed `configuration`), `WorkoutActivityState.swift`, `TimerEngine.swift` (add `Equatable`), `SessionFixture.swift:115`, and the helpers in `WorkoutActivityStateTests.swift:11` and `WorkoutActivityDisplayTests.swift:11`.
- Test: no new test. The activity tests must stay green.
- Verify: `SWT`.
- Risk: low.
- Sources: timing-7.

**33. Split the AudioCuePlayer hold API and share one queue helper**
- Change: `AudioCuePlayer.swift:137-247`, `WorkoutKeepAlive.swift:47,69`, `AudioCuePlayerTests.swift`, `plans/active/live-activities/plan.md:39`.
- Steps:
  1. RED: rename the test calls to `hold()` and `release()`. The tests fail to compile.
  2. Delete `onHeld` and `holdReportsWhetherTheSessionIsOn`. Keep `RefusingOnceAudioSession`.
  3. Add a private `enqueue(cancellingCue:_:)` helper. It keeps the `lastIsCue` rule exactly.
  4. Keep the `isHeld` guards.
- Test: the renamed tests from step 1. The expected `calls` arrays do not change.
- Verify: `XB_IOS -only-testing:FitnessTimerTests/AudioCuePlayerTests`.
- Risk: medium. AGENTS.md has ordering rules for the audio queue. Follow them.
- Sources: services-2, di-2, deadcode-2, dup-16.

**34. Share the preview adapters**
- Change: `FitnessTimer/Features/PreviewSupport.swift` (new, `#if DEBUG`, internal `@MainActor PreviewClock` and `SilentPreviewServices`), `TimerPreviews.swift:49-76,90-109`, `WatchPreviews.swift:39-61,79-86`.
- Steps:
  1. Delete the four private classes.
  2. Use one services instance in the watch Controls preview.
  3. Add a private `displayPreview(_:at:on:)` helper for the three TimerDisplay previews.
  4. Do not add production `No*` types.
- Test: no new test. This is preview-only code.
- Verify: iOS and watch Debug builds. Then open both preview canvases.
- Risk: low.
- Sources: features-misc-widgets-4, features-misc-widgets-6, watch-app-6, testing-2, deadcode-10.

**35. Share one source-checks script**
- Change: `Scripts/check_sources.sh` (new), `Scripts/verify.sh:4-7`, `ci_scripts/ci_post_clone.sh:17-20`, `Scripts/tests/test_verify.py:64` (copy the new file), `docs/xcode-cloud.md:17`.
- Test: the existing `test_verify` assertions on `events[:4]` must not change.
- Verify: `python3 -m unittest Scripts/tests/test_verify.py`.
- Risk: low.
- Sources: scripts-release-12, scripts-verify-build-4.

**36. Simplify the release scripts**
- Change: `Scripts/submit_release.py`, `Scripts/distribute.py`, and their tests.
- Steps:
  1. RED: `get_or_none` returns None for 404 and raises again for 403.
  2. Use `get_or_none` at the 3 sites.
  3. In `checked_build`, return `b if build_ready(b) else None`. INVALID and FAILED now give RuntimeError. Update the test.
  4. RED: `wait_until(lambda: "x", deadline=0, message="m", …)` returns "x". Make it check first, and add the `message` parameter.
  5. Use `wait_until` in `resolve_build` and `wait_internal`. Each wait keeps its own deadline.
  6. Delete the `time.monotonic` patches in the tests.
- Test: the RED tests from steps 1 and 4.
- Verify: `PYT`.
- Risk: low. Keep the resume text in the timeout messages.
- Sources: scripts-release-4, scripts-release-5, scripts-release-6, dup-18 (loop part).

**37. Simplify the store scripts**
- Change: `Scripts/store_assets.py`, `Scripts/store_listings.py`, `Scripts/tests/test_store_assets.py`, `Marketing/AppStore/README.md:19-20`.
- Steps:
  1. Move LISTING into `LISTINGS["en"]`. Add `listing_file(language)`. Make the `listing_markdown` argument required.
  2. Add a `LIMITS` table and delete the duplicate length checks.
  3. Add `WATCH_FILES` and use it in 3 places. RED: an `expected_outputs` assertion for watch-46mm.
  4. Add a `LAYOUTS` table in `render_html`. RED: the Duo frame is 2331×1640.
  5. Add a `_fill` template helper.
- Test: the RED tests from steps 3 and 4. `test_committed_listing_files_match_the_generator` and `test_store_outputs` pin the output.
- Verify: `PYT`.
- Risk: low.
- Sources: scripts-store-2, scripts-store-3, scripts-store-4, scripts-store-5, scripts-store-6.

**38. Remove duplication from the Python test modules**
- Change: `test_source_strings.py`, `test_store_assets.py`, `test_distribute.py`, `test_submit_release.py`.
- Steps:
  1. Import `CATALOG`, `ROOT` and `SPECIFIER` from `test_string_catalog`.
  2. Fix the "Spanish" text.
  3. Import `translated_languages` (the function only).
  4. Move the AppStoreAPI 204 test into `test_submit_release`.
  5. Merge `AppleResponseTests` into `LocalDistributionTests`. Keep all three tests.
  6. Use `sys.path.insert` with a plain `import`.
- Test: the test count must stay the same.
- Verify: `PYT`.
- Risk: none.
- Sources: scripts-verify-build-7, project-config-7, scripts-release-9.

**39. Share one UI-test support folder**
- Change:
  - `UITestSupport/` (new). In Xcode, make it a synchronized group in both UI-test targets.
  - Move `StoreLanguage.swift` and `XCUIApplication+CleanStore.swift` (the phone version) into it.
  - Delete both per-target copies.
  - Add `UITestSupport` to `.swiftlint.yml`.
- Steps:
  1. Add `withCleanStore(…, hapticHardware: Bool = false, elapsed: Int? = nil)`.
  2. Add `XCUIApplication.waitForPhase(_:timeout:)`. It uses XCTWaiter and passes file and line.
  3. Add `StoreLanguage.named(_:)` with a `guard` and `preconditionFailure`.
- Test: no new test.
- Verify: build for testing on both schemes. Then run `HelpLinksTests` and `WatchHelpLinksTests`.
- Risk: medium. This is a project-file edit.
- Sources: ui-tests-b-8, watch-ui-tests-1, testing-4, dup-1, deadcode-15, watch-ui-tests-6, dup-3 (UI part).

**40. Use the shared UI-test helpers everywhere**
- Depends on item 39.
- Steps:
  1. Replace the 19 `-assumeHapticHardware` appends. StoreScreenshotTests uses `!isPad`. The default stays false, because the iPad absence check needs it.
  2. Replace the 5 `-storeScreenshotElapsedSeconds` sites.
  3. Replace the 15 phone phase waits and the 10 watch phase waits. Keep each timeout.
  4. Replace the phone single swipes with `reach` (LaunchTests:12,86,98, StoreScreenshotTests:135, HelpLinksTests:22).
  5. Replace the watch swipes with `reveal` (the sites listed in dup-2). Delete `revealReset`. Keep the `swipeDown` at WatchWorkoutTests:229.
- Test: no new test.
- Verify: both full UI test plans, run once.
- Risk: low.
- Sources: ui-tests-a-3, testing-3, deadcode-16, ui-tests-b-4, ui-tests-b-5, watch-ui-tests-3, watch-ui-tests-5, dup-2.

**41. Make the UI-test helpers easier to use**
- Steps:
  1. Add `let timerModes` in `LayoutAssertions.swift`. Use it at 6 sites.
  2. Move `assertInsideWindow` into `LayoutAssertions` and pass file and line. Keep `assertOnScreen`.
  3. Make `assertVisible` use the scroll view that contains the element. Delete `PoseLayoutTests.primary` and `PoseLayoutTests.visible`.
  4. Use `StoreLanguage.named` in LanguageLayoutTests and WatchLanguageLayoutTests. Keep the explicit `start` and `restTitle` values.
  5. Move the wheel helpers onto `XCUIElement`. Delete `becomes`.
  6. Add `waitForModeList` and `openMode`. Keep the probe at WatchPersistenceTests:294.
  7. Set `continueAfterFailure = false` in `WatchWorkoutTestCase.setUp`.
- Test: no new test.
- Verify: both UI test plans. Run PoseLayoutTests on the Duo simulator if it is available.
- Risk: low.
- Sources: ui-tests-a-2, ui-tests-a-5, ui-tests-a-7, ui-tests-a-8, ui-tests-b-7, watch-ui-tests-2, watch-ui-tests-4, watch-ui-tests-7.

**42. Use one id for "go again" on both platforms**
- Change: `WorkoutView.swift:147`, and add `FitnessTimerUITests/CompletionRestartTests.swift` (new).
- Steps:
  1. RED: finish a short Intervals workout with the fast clock. Tap `timer.restart`. Expect that `timer.phase` leaves "Done".
  2. Change the identifier from `timer.start` to `timer.restart`.
- Test: the RED test from step 1.
- Verify: `XB_IOS -only-testing:FitnessTimerUITests/CompletionRestartTests`.
- Risk: low.
- Sources: dup-4 (revised).

**43. Simplify store_screenshots.sh and move icon rendering into store_assets.py**
- Depends on item 61.
- Steps:
  1. Share one `xcodebuild` argument array between `build` and `capture`.
  2. Make `capture` take `$5`. Delete the `STORE_DEVICE` environment channel.
  3. Add an `icons` subcommand to `store_assets.py`. It uses `chrome_command` and `_strip_alpha` and keeps the `CHROME` override.
  4. Delete `render_icons.sh`.
  5. Update `AGENTS.md:39`, `README.md:96` and `Marketing/AppStore/README.md:105`.
- Test: no new test.
- Verify:
  - `bash -n Scripts/store_screenshots.sh`.
  - One run with `STORE_DEVICES=watch STORE_LANGUAGES=en STORE_OUTPUT_DIR=$(mktemp -d)`.
  - One icon run: `git diff --stat` must show no icon change.
- Risk: low.
- Sources: scripts-store-11, scripts-store-12.

### C. DI and testing

**44. Make AudioCuePlayer handle audio interruptions**
- Change: `AudioCuePlayer.swift`, `TimerRootView.swift:25-27` (and its `import AVFAudio`), `WatchTimerRootView.swift:42-44` (and its `import AVFAudio`), `TimerSession.swift:158-160` (delete), `WorkoutKeepAlive.swift` (delete the observers and the `observe` helper).
- Steps:
  1. RED in AudioCuePlayerTests: a held player gets `handleInterruption(ended: true)`, and the session records a second activation.
  2. RED: an unheld player gets `handleInterruption(ended: true)`, and the session records nothing.
  3. RED: a cue is playing and a `.began` notification arrives on a private `NotificationCenter`. Expect `setActive(false)`.
  4. Add `handleInterruption(ended:)` and `handleMediaServicesReset()`.
  5. Add the init parameter `notifications: NotificationCenter = .default`. Use `queue: .main` with `MainActor.assumeIsolated`.
  6. Keep the observer tokens. Use an isolated `deinit` if you need to remove them.
  7. Move the `background` log lines into AudioCuePlayer.
- Test: the RED tests from steps 1 to 3.
- Verify: `XB_IOS -only-testing:FitnessTimerTests/AudioCuePlayerTests`, then a watch build. Do a phone-call test on a device and report the result honestly.
- Risk: medium. After this change, `.ended` no longer calls `stop()`. This is intended.
- Sources: di-3, dup-6, deadcode-3, features-running-8, watch-app-5.

**45. Parse launch arguments once**
- Change:
  - `FitnessTimer/Timing/LaunchOptions.swift` (new, `nonisolated`, holds the 6 argument constants).
  - `TimerDependencies.swift` (`makeTimerClock(_ options:)`, delete `fromArguments`).
  - `WorkoutStore.swift`, `AudioCuePlayer.swift` (delete `muteArgument`, `makeCuePlayer` and the stored `isMuted`).
  - `HealthWorkoutAccess.swift` (delete `makeBackgroundAccess`), `HapticFeedbackPlayer.swift` (delete `hardwareSupportsHaptics`).
  - `FitnessTimerApp.swift`, `FitnessTimerWatchApp.swift`.
  - The doc comment in the UI-test CleanStore helper.
- Steps:
  1. RED: add `FitnessTimerTests/LaunchOptionsTests.swift` (new, portable). Cover each argument, a missing value, `fast`, scale 1 and 51, and seconds -4. Also check that the frozen clock wins.
  2. Add `LaunchOptions` and use it in both app inits.
  3. Delete the parse tests in the 5 old test files. Keep the clock behavior tests.
- Test: the RED test from step 1.
- Verify: `SWT`, `XB_IOS -only-testing:FitnessTimerTests`, and `XB_IOS -only-testing:FitnessTimerUITests/CueControlTests`.
- Risk: low.
- Sources: di-4. This item replaces services-6, persistence-app-5, timing-tests-6 and timing-tests-10.

**46. Inject a base clock into FrozenTimerClock**
- Change: `TimerDependencies.swift:146-165`, `SessionFixture.swift` (move `SteppedClock` here and add `await Task.yield()` to it), `FrozenTimerClockTests.swift`.
- Steps:
  1. RED: build `FrozenTimerClock(elapsed:, base: SteppedClock())`. Expect `base.updates == 1`.
  2. Add the `base` parameter.
  3. Keep the trailing `reset()`.
- Test: the RED test from step 1.
- Verify: `SWT --filter FrozenTimerClock`.
- Risk: low.
- Sources: timing-9, timing-tests-4.

**47. Fix the watch: a completed session shows on the next mode**
- Change: `WatchTimerRootView.swift:10-13,117`, `FitnessTimerWatchUITests/WatchWorkoutTests.swift` (add the new class `WatchModeSwitchAfterCompletionTests`).
- Steps:
  1. RED: finish a short EMOM. Tap Back. Open AMRAP. Expect `timer.start` and no `timer.restart`.
  2. In the path setter, call `session.reset()` when `!session.isLocked`.
  3. At line 117, use `session.configuration.mode`.
  4. In a separate commit, move the `scenePhase` handling into `FitnessTimerWatchApp`.
- Test: the RED test from step 1.
- Verify: `XB_WATCH -only-testing:FitnessTimerWatchUITests/WatchModeSwitchAfterCompletionTests`.
- Risk: low.
- Sources: watch-app-1, watch-app-7.

**48. Fix TimerSession tests that cannot fail**
- Change: `TimerSessionTests.swift:26-63,146-148`, `TimerSessionHapticsTests.swift:36`, `TimerSessionBackgroundTests.swift:6,9,45,53`, `SessionFixture.swift:20,43-45`.
- Steps:
  1. Record `stopsBefore`. Expect exactly one more stop.
  2. To prove the test is RED, comment out the `didSet` stop. The test must fail.
  3. Delete the haptics-test stop check.
  4. Make the cue count exact (`== cuesBefore`).
  5. Fix the comment to "four phases".
  6. Rename to `startBeginsTheKeepAliveInEveryMode`.
  7. Split `restCuesPauseAndInvalidActions` into 6 tests. Keep the away-recovery case.
  8. Make `ManualTimerClock` throw `CancellationError`. Delete the cleanup-only `reset()` lines.
  9. Fix the fixture comments.
- Test: the strengthened assertions from steps 1 to 7.
- Verify: `SWT --filter TimerSession`.
- Risk: none.
- Sources: timing-tests-1, timing-tests-8, timing-tests-9, timing-tests-12, timing-tests-13.

**49. Move the engine checks out of the readout tests and pin the locale**
- Steps:
  1. Add the parameterized EMOM and intervals cue tests to TimerEngineTests. Confirm that they pass.
  2. Remove the `engine.cue` and `.round` checks from TimerReadoutTests.
  3. Pass `locale: english` at lines 23, 38 and 58.
- Test: the new TimerEngineTests cases.
- Verify: `SWT --filter 'TimerEngine|TimerReadout'`.
- Risk: none.
- Sources: domain-small-5 (revised).

**50. Close the persistence test gaps**
- Change: `WorkoutStoreTests.swift`.
- Steps:
  1. Check `isHapticsEnabled` in the empty-store, corrupt-store and round-trip tests.
  2. Call `select(nil)` and expect it to persist.
  3. A duplicate rename throws, and the stored presets do not change.
  4. To prove the tests can fail, flip `?? true` and remove `store.selectedMode = mode`. The tests must fail. Then undo both.
- Test: the new expectations from steps 1 to 3.
- Verify: `SWT --filter 'WorkoutStore|WorkoutLibrary'`.
- Risk: none.
- Sources: persistence-app-4.

**51. Extract CompletionLine**
- Change: `WorkoutStage.swift` (add `CompletionLine` and the `rounds(_:)` resource), `WorkoutView.swift:175-191` (delete `CompletionSummary`), `ExternalTimerView.swift:85`, `WatchTimerRootView.swift:118-122`, `WorkoutDraft.swift:73`.
- Steps:
  1. RED: an AMRAP and a timed case, in English and Spanish. Use the catalog values.
  2. Keep the current watch behavior.
- Test: the RED test from step 1.
- Verify: `SWT`, then `PYT`.
- Risk: low.
- Sources: features-running-3.

**52. Extract RoundScheduleEntry**
- Change: `WorkoutStage.swift`, `RoundSchedule.swift:14-41`.
- Steps:
  1. RED: an EMOM with 3 rounds, in round 2, gives `[.finished, .current, .upcoming(60)]`.
  2. Add a second RED case for intervals during rest.
- Test: the RED tests from steps 1 and 2.
- Verify: `SWT --filter WorkoutStage`.
- Risk: low.
- Sources: features-setup-9.

**53. Extract RunningLayout**
- Change: `FitnessTimer/Domain/RunningLayout.swift` (new), `FitnessTimerTests/RunningLayoutTests.swift` (new), `RunningWorkoutView.swift:30-153`, `WorkoutView.swift:82-83`.
- Steps:
  1. RED: write the cases listed in features-running-6.
  2. Copy the arithmetic exactly. Do not change the preparation and completion layouts.
- Test: the RED tests from step 1.
- Verify: `SWT`, then `XB_IOS -only-testing:FitnessTimerUITests/LayoutTests`.
- Risk: medium. The layout values must not change.
- Sources: features-running-6.

**54. Inject WorkoutKeepAlive's dependencies and test it**
- Depends on items 10, 33 and 44.
- Change:
  - `TimerDependencies.swift`: add `@MainActor protocol AudioHolding { hold(); release() }`. The test fake uses it.
  - `WorkoutKeepAlive.swift`: add `init(cues:notifications:startWorkoutSession:)`.
  - `HealthWorkoutAccess.swift`: add `HealthWorkoutSession.start`, which returns an end handler or nil.
  - `FitnessTimerTests/WorkoutKeepAliveTests.swift` (new, `#if os(iOS)`).
- Test (RED):
  - `begin` then `end` records `[hold, release]` and calls the end handler once.
  - A second `end`, or an `end` before `begin`, records nothing.
  - A nil start still holds the audio.
  - `willTerminate` on the injected center releases the audio.
- Verify: `XB_IOS -only-testing:FitnessTimerTests/WorkoutKeepAliveTests`, then `swift build --build-tests`.
- Risk: medium. Check the background behavior on a device.
- Sources: services-5.

**55. Fix the string scanner**
- Change: `Scripts/tests/test_source_strings.py:35-36`.
- Steps:
  1. RED: `assertIn` the multi-line `WorkoutDraft.swift:86-87` literal.
  2. Scan the whole file text. Compute the line number from the newline count.
- Test: the RED assertion from step 1.
- Verify: `python3 -m unittest Scripts/tests/test_source_strings.py`.
- Risk: none. Today it finds 150 literals, and all are in the catalog.
- Sources: scripts-verify-build-1.

**56. Test the verify.sh simulator-name path and fix the simulator error message**
- Change: `Scripts/tests/test_verify.py` (fake `xcrun`, copy `select_simulator.py`), `Scripts/select_simulator.py:19`, `test_select_simulator.py`.
- Steps:
  1. RED: with empty IDs, expect the phone-by-name and watch-by-name destinations.
  2. RED: the error message says "No available watchOS simulator named 'Unavailable'".
- Test: the RED tests from steps 1 and 2.
- Verify: `PYT`.
- Risk: none.
- Sources: scripts-verify-build-2, scripts-verify-build-8.

**57. Check the embedded widget extension in distribution**
- Change: `Scripts/distribute.py:128-160`, `test_distribute.py:142-151`.
- Steps:
  1. RED: a widget CFBundleVersion "41", a widget version "2.0.0", or a wrong widget bundle id raises ValueError.
  2. Make `check_bundle_metadata` take `(info, id)` pairs.
  3. Require exactly one `PlugIns/*.appex`.
  4. Run the signing loop over all three bundles. Run the resource check only on the app and the watch app.
- Test: the RED tests from step 1.
- Verify: `PYT`. Do one real `distribute.py build` before you rely on the check.
- Risk: low.
- Sources: scripts-release-1, project-config-2.

**58. Test tester_notes and the successful upload path**
- Change: `distribute.py:298-367`, `test_distribute.py`.
- Steps:
  1. RED: change to `tester_notes(api, identifier, notes)`.
  2. Test PATCH, POST and a readback mismatch.
  3. Add `test_upload_happy_path_records_each_step`.
- Test: the RED tests from steps 1 to 3.
- Verify: `PYT`.
- Risk: none.
- Sources: scripts-release-8.

**59. Read the App Store Connect credentials once**
- Change: `submit_release.py:117-121`, `distribute.py:167-188,345,410`.
- Steps:
  1. RED: `test_signing_arguments_use_given_credentials`.
  2. Make `AppStoreAPI(issuer, key_id, private_key)` read no environment.
  3. Add a `Credentials` NamedTuple.
  4. Delete `api_client`.
- Test: the RED test from step 1.
- Verify: `PYT`.
- Risk: low.
- Sources: scripts-release-7, dup-18 (credentials part).

**60. Keep the HTTP status when the error body is not JSON**
- Change: `submit_release.py:141-144`.
- Steps:
  1. RED: a 502 with `<html>` raises `AppStoreAPIError(502)`.
  2. Parse the body in `try/except ValueError` and fall back to `error.reason`.
- Test: the RED test from step 1.
- Verify: `PYT`.
- Risk: none.
- Sources: scripts-release-10.

**61. Add guard tests for the generated assets**
- Change:
  - `Scripts/generate_sounds.py`: add `TONES` and `main(output)`, and stop writing files at import time.
  - `Scripts/tests/test_generate_sounds.py` (new).
  - `Scripts/tests/test_store_outputs.py`: add an icon test (1024×1024, color type 2).
  - `Scripts/tests/test_string_catalog.py`: check the StoreLanguage codes, work and rest words against the catalog.
  - `Scripts/store_assets.py` `_strip_alpha`: add `-define png:exclude-chunks=date,time`, then commit the icons again once. ImageMagick writes date/time chunks, so today every icon render changes the bytes; without them the icon guard test and a `git diff --stat` icon check are stable.
- Test (RED):
  - The import test fails until `main` exists.
  - Point the icon test at an RGBA PNG and see it fail.
  - Change one StoreLanguage word and see the catalog check fail.
- Verify: `PYT`.
- Risk: none.
- Sources: scripts-store-9, scripts-store-10, dup-19.

**62. Add a Double Tap device-only test plan (owner decision)**
- Change:
  - `WatchDoubleTapTests.swift:7,11-14`: delete the XCTSkip.
  - `TestPlans/FitnessTimerWatch.xctestplan`: add `skippedTests`.
  - `TestPlans/FitnessTimerWatchDevice.xctestplan` (new). Attach it to the FitnessTimerWatch scheme as a non-default plan.
  - Change "four test plans" in AGENTS.md:16, README.md:54 and docs/xcode-cloud.md:19.
  - Update README.md:91-93, docs/research/features/README.md:30 and the Shipped row, docs/local-distribution.md:54, plans/active/watch-double-tap/tasks.md:9 and plans/active/first-release/tasks.md:25.
- If the owner chooses deletion: delete the class, and keep PrimaryActionTests.
- Test: no new test.
- Verify: the watch plan reports 0 skipped tests.
- Risk: the scheme edit must be done in Xcode.
- Sources: docs-plans-2, deadcode-14.

### D. Docs and plans

**63. Update the TestFlight notes**
- Change: `TestFlight/WhatToTest.en-US.txt`.
- Steps:
  1. Remove the "New:" prefixes.
  2. Add a paragraph about the Health sheet, the locked workout and the Live Activity. Also say that a declined run still plays cues, and that nothing is saved to Health.
  3. Read `WorkoutLiveActivity.swift` first, and describe only what it shows.
- Test: none.
- Sources: scripts-release-13.

**64. Fix stale documentation**
- Change:
  - `README.md`: add a Lock Screen bullet, Privacy text, `FitnessTimerWidgets/` in the path table, `.widgets` at lines 100-101, and a status line with no build number.
  - `docs/local-distribution.md`: delete lines 51-62 and replace them with a pointer. Delete the serial-UI sentences at line 22. Fix the missing spaces.
  - `docs/xcode-cloud.md`: delete the paragraphs at lines 48 and 50, but keep the heading. Delete the version row. Add the widgets row. Use "All three targets". Fix lines 68 and 72.
  - `docs/research/features/README.md`: fix lines 7 and 72. Move the Duration wheel row to Shipped.
  - `docs/research/features/duration-picker.md:5`, `docs/research/features/silent-audio-keep-alive.md:23`.
  - `docs/app-behavior.md`: fix the links at line 89. Remove the preview counts at lines 83 and 85.
  - `AGENTS.md`: add a sentence about `generate_sounds.py` (or `generate_sounds.py` with its `main`).
- Test: none.
- Risk: the owner must confirm that the privacy text matches the App Store answers.
- Sources: docs-plans-4, docs-plans-5, docs-plans-6, docs-plans-7, docs-plans-8, deadcode-20.

**65. Archive the finished plans (owner check)**
- Steps:
  1. Run `git mv` to `plans/archive/` for: automatic-testflight, cloud-layout-assertions, duo-layout, local-distribution, setup-subtitle, watch-ui-redesign.
  2. Move parallel-verification after you confirm that faster-tests covers its open item.
  3. Move rest-work-cycle only after you copy its device item into an active plan.
  4. Leave aquilon-cloud-watch in place. Its note says to keep it.
  5. Leave the plans with open tasks in place.
  6. Ask the owner about the untracked `background-live-activity-review/`. It is not recoverable after deletion. You can archive it with a "Superseded by 86157a7" line.
  7. Add the archive rule to AGENTS.md.
  8. Fix the links: `grep -rn 'plans/active/' --exclude-dir=.git .`
- Test: none.
- Sources: docs-plans-1, docs-plans-3, deadcode-19.

## Rejected or deferred

- **scripts-verify-build-3** (delete `-Xswiftc -warnings-as-errors`, keep `unsafeFlags`). It conflicts with persistence-app-1. Item 16 keeps the gate in the tested scripts and deletes the non-portable `unsafeFlags`.
- **di-1 and dup-7** (inject access and HKHealthStore into the keep-alive). Item 10 is a pure deletion and does the same job with less code. Item 54 adds the test seam.
- **services-6, persistence-app-5, timing-tests-6, timing-tests-10.** Item 45 (`LaunchOptions`) replaces them.
- **di-2.** Item 33 replaces it, with `hold()` and `release()`.
- **domain-small-2** (`phaseTitle` on TimerReadout). Item 23 puts `TimerPhase.title(isPaused:)` on the phase instead. It reaches the views that build no readout, and the widget.
- **features-running-10** (`preconditionFailure` in the draft). Item 11 delegates to one init, so it needs no trap.
- **features-running-4** (`.textCase` in place of `.uppercased()`). It brings no proven gain and puts the caption UI labels at risk.
- **dup-3** (shared launch-argument enum compiled into the UI tests) and **dup-4** (typed accessibility-ID enum). They need new target membership. Items 39 and 42 fix the concrete defects.
- **dup-5** (production `NoCues`, `NoHaptics` and `NoScreenAwake`, and deleting WatchScreenController). The named watch adapter documents the display-sleep policy. Item 34 keeps the preview adapters DEBUG-only.
- **dup-1, `capture`/`settle` sharing and the `reveal`/`reach` merge.** The two helpers wait in different ways. Item 21 makes `capture` private instead.
- **project-config-6 (d)** (TargetAttributes). Xcode rewrites it.
- **deadcode-15** (original membership approach). It is brittle. Item 39 uses the shared folder.
- **ui-tests-a-2** (route `assertOnScreen` through the X-only check). It weakens the LongText tests.
- **scripts-store-4** (original: raw watch shots in SHOTS). Shot needs fields that mean nothing for a raw copy. Item 37 uses `WATCH_FILES`.
- **features-running-6** (`size.height < 650` in RunningLayout). That code belongs to other screens and is left out.
- **watch-app-2** (`canAdjust` on WorkoutField). Item 26 uses `WorkoutDraft.canAdjust`.

## Coverage

- **File groups reviewed:** domain-small, domain-workout, timing, timing-tests, services, persistence-app, features-setup, features-running, features-misc-widgets, watch-app, ui-tests-a, ui-tests-b, watch-ui-tests, scripts-release, scripts-store, scripts-verify-build, project-config, docs-plans.
- **Cross-cutting lenses:** di, testing, dup, deadcode.
- **Totals:** 355 files, 200 findings. They merge into 65 work items.
- **Lead spot-checks (confirmed in code):**
  - the 7 `try? draft.configuration()` sites;
  - the 6 "Paused" ternaries and the 2 catalog copies;
  - `stopAudio`, `beginBackgroundRun` and `previousElapsed` usage;
  - the duplicate `requestAuthorization` and `generation` in WorkoutKeepAlive;
  - the identical StoreLanguage.swift files;
  - no `appex` or `PlugIns` in distribute.py;
  - `unsafeFlags` against `-Xswiftc` in verify.sh, CI and test_verify;
  - the watch path setter has no `reset()`, but the phone has one;
  - the TimerReadout `.preparing` branch falls through to `compact`;
  - the `onHeld` callback sites and the `XCTSkip` in WatchDoubleTapTests.