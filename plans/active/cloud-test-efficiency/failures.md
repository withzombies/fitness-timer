# Cloud build 126 failure inventory

Final state: **ERRORED**, finished November 20 at 16:10:08 UTC, about 81 minutes after starting. The initial UI showed 31 issue records; the completed report contains **52 test-failure issue records across 24 test functions and 34 failing destination/test runs**. All 276 test functions now have results for all eight scheduled iOS destinations.

Source: Apple API snapshots `run-complete.json`, `issues-complete.json` and `tests-complete.json` under `.build/cloud-test-audit/`. Messages below refer to the reviewed commit `62b03f1`, so source line numbers precede the fixes.

## Findings

- Confirmed app defect: clear mode button backgrounds yielded text-sized unselected hit targets on iPad. Reproduced two strict width tests failing locally, then passing on iPad and iPhone after a full-segment content shape. Eight failing iPad width-test runs share this cause.
- Confirmed test timing flaw: the control and long-preset checks use a 10x clock but Cloud queries take190–286seconds. Several errors show the completed screen instead of running controls. Freeze only single-workout control/layout checks using the existing injected clock; progression tests remain advancing.
- Confirmed test-helper flaw: `HelpLinksTests` cannot reach an offscreen lazy List row because `reach` waits for existence/frame before scrolling. Cloud SE recording/activity trace shows Privacy belowviewport, existsfalse, and no swipes. Fix scrolling before readiness checks while retaining final hittability assertions.
- Unresolved simulator/automation symptoms: missing process ID, background assertion failure, UI query timeout, late/stale phase results, and missing/offscreen controls. Do not claim these are fixed by a larger timeout or by the hit-area change.
- Downloaded crash bundles contain only Apple service crashes (none named FitnessTimer or its test runner): KonaSynthesizer missing AudioToolbox/dyld at launch, AppIntentsLiveEntityService traps and WidgetRenderer scene-create watchdog termination. The latter records128seconds total CPU vs0.224seconds application CPU, consistent with system contention. This is evidence of simulator instability, not proof of the cause of every app-process/query failure.

Additional final-report symptoms include a toolbar-position assertion, missing wheel controls/values, late lead-in observations and missing Help text. These remain separately identified; the final Cloud report alone does not establish whether each is a layout defect, delayed accessibility snapshot or simulator failure. Do not label them fixed without reproduction or fresh Cloud evidence.

## Failed test/device runs

| Test | Destination | Seconds | Test-result message |
| --- | --- | ---: | --- |
| `AmrapRotationTests.testAmrapFitsEveryRotationWithoutScrolling()` | iPad mini (6th generation) | 1.8 |  |
| `AmrapRotationTests.testAmrapFitsEveryRotationWithoutScrolling()` | iPhone 16 | 145.9 |  |
| `CueControlTests.testHapticsAndSoundToggleIndependently()` | iPhone 16 Pro Max | 283.6 |  |
| `DurationWheelTests.testRestStopsAtFiveSecondsAndTheWheelShowsIt()` | iPhone 16 Pro Max | 52.9 |  |
| `EmomLifecycleTests.testEmomCanBeConfiguredStartedPausedAndReset()` | iPhone 16 Pro Max | 197.9 | XCTAssertTrue failed |
| `EmomRotationTests.testEmomFitsEveryRotationWithoutScrolling()` | iPad mini (6th generation) | 28.9 |  |
| `EmomRotationTests.testEmomFitsEveryRotationWithoutScrolling()` | iPhone 16 Pro | 151.1 |  |
| `ForegroundTests.testRunningClockResumesAfterReturningFromTheHomeScreen()` | iPhone 16 Pro | 199.9 |  |
| `FrenchModeLabelWidthTests.testFrenchIntervalsLabelGetsTheRoomItNeeds()` | iPad (10th generation) | 8.8 | XCTAssertGreaterThan failed: ("93.0") is not greater than ("184.0") - INTERVALLES has no more room than EMOM |
| `FrenchModeLabelWidthTests.testFrenchIntervalsLabelGetsTheRoomItNeeds()` | iPad Air 13-inch (M2) | 19.8 | XCTAssertGreaterThan failed: ("93.0") is not greater than ("184.0") - INTERVALLES has no more room than EMOM |
| `FrenchModeLabelWidthTests.testFrenchIntervalsLabelGetsTheRoomItNeeds()` | iPad Pro 13-inch (M4) | 9.1 | XCTAssertGreaterThan failed: ("93.0") is not greater than ("184.0") - INTERVALLES has no more room than EMOM |
| `FrenchModeLabelWidthTests.testFrenchIntervalsLabelGetsTheRoomItNeeds()` | iPad mini (6th generation) | 28.5 | XCTAssertGreaterThan failed: ("93.0") is not greater than ("184.0") - INTERVALLES has no more room than EMOM |
| `GermanAccessibilityLayoutTests.testGermanStaysReachableAtAccessibilityTextSizes()` | iPhone 16 | 110.3 |  |
| `GermanLongPresetNameTests.testGermanWithTheLongestPresetNameKeepsEveryControlOnScreen()` | iPhone SE (3rd generation) | 201.7 |  |
| `HelpLinksTests.testAboutFeedbackTVAndPrivacyAreReachableFromSetup()` | iPhone 16 | 16.0 | Asynchronous wait failed: Exceeded timeout of 15 seconds, with unfulfilled expectations: "Expect predicate `BLOCKPREDICATE(0x10f6016b0)` for object "help.privacy" Any". |
| `HelpLinksTests.testAboutFeedbackTVAndPrivacyAreReachableFromSetup()` | iPhone SE (3rd generation) | 48.4 | Asynchronous wait failed: Exceeded timeout of 15 seconds, with unfulfilled expectations: "Expect predicate `BLOCKPREDICATE(0x10f6016b0)` for object "help.privacy" Any". |
| `HelpLinksTests.testGermanHelpUsesTheSystemControlNames()` | iPhone 16 | 12.4 |  |
| `IntervalsRotationTests.testIntervalsFitsEveryRotationWithoutScrolling()` | iPad Air 13-inch (M2) | 110.6 |  |
| `JapaneseAccessibilityLayoutTests.testJapaneseStaysReachableAtAccessibilityTextSizes()` | iPhone SE (3rd generation) | 140.8 |  |
| `JapaneseModeLayoutTests.testJapaneseKeepsEveryModeOnScreen()` | iPad mini (6th generation) | 120.8 | Failed to get matching snapshots: Timed out while evaluating UI query. |
| `JapaneseModeLayoutTests.testJapaneseKeepsEveryModeOnScreen()` | iPhone 16 Pro | 196.4 | Failed to get matching snapshots: Timed out while evaluating UI query. |
| `LaunchTests.testAmrapRoundControls()` | iPhone 16 Pro Max | 315.1 |  |
| `LaunchTests.testNewIntervalShowsCountdownBeforeStarting()` | iPhone 16 Pro Max | 58.3 |  |
| `PersistenceTests.testRunningWorkoutIsNotRestored()` | iPhone SE (3rd generation) | 274.3 |  |
| `PhaseAccessibilityTests.testSpanishPhaseValuesKeepTheirSemanticCase()` | iPhone 16 | 229.5 |  |
| `PoseLayoutTests.testEveryModeFitsCurrentPose()` | iPhone SE (3rd generation) | 17.6 |  |
| `RestRotationTests.testRestFitsEveryRotationWithoutScrolling()` | iPhone 16 | 78.5 |  |
| `RussianModeLabelWidthTests.testRussianIntervalsLabelGetsTheRoomItNeeds()` | iPad (10th generation) | 8.6 |  |
| `RussianModeLabelWidthTests.testRussianIntervalsLabelGetsTheRoomItNeeds()` | iPad Air 13-inch (M2) | 8.4 |  |
| `RussianModeLabelWidthTests.testRussianIntervalsLabelGetsTheRoomItNeeds()` | iPad Pro 13-inch (M4) | 9.1 |  |
| `RussianModeLabelWidthTests.testRussianIntervalsLabelGetsTheRoomItNeeds()` | iPad mini (6th generation) | 50.0 |  |
| `SetupLayoutTests.testStartSpansTheModePickerAndTheToolbarSitsAboveIt()` | iPhone 16 Pro | 8.4 |  |
| `SpanishAccentedFontTests.testAccentedTextRendersInTheAppFont()` | iPhone 16 Pro | 155.2 | failed - The phase is Trabajo, not Prepárate, after 3.0 seconds |
| `SpanishModeLayoutTests.testSpanishKeepsEveryModeOnScreen()` | iPad mini (6th generation) | 20.4 |  |

## All 52 final issue records

| # | Source | Message |
| ---: | --- | --- |
| 1 | `FitnessTimerUITests/PhaseAccessibilityTests.swift:16` | failed - The phase is PREPÁRATE, not Trabajo, after 8.0 seconds |
| 2 | `FitnessTimerUITests/LanguageLayoutTests.swift:18` | Application 'dev.aquilon.fitnesstimer' does not have a process ID |
| 3 | `FitnessTimerUITests/SetupLayoutTests.swift:24` | XCTAssertLessThanOrEqual failed: ("64.0") is greater than ("27.0") - presets.open is not above the mode picker |
| 4 | `FitnessTimerUITests/ForegroundTests.swift:15` | failed - The phase is Get ready, not Work, after 8.0 seconds |
| 5 | `FitnessTimerUITests/LayoutTests.swift:131` | Asynchronous wait failed: Exceeded timeout of 3 seconds, with unfulfilled expectations: "Expect predicate `isHittable == 1` for object "timer.pause" Button". |
| 6 | `FitnessTimerUITests/LaunchTests.swift:80` | XCTAssertTrue failed |
| 7 | `FitnessTimerUITests/DurationWheelTests.swift:23` | XCTAssertTrue failed |
| 8 | `FitnessTimerUITests/LayoutTests.swift:131` | Asynchronous wait failed: Exceeded timeout of 3 seconds, with unfulfilled expectations: "Expect predicate `isHittable == 1` for object "timer.pause" Button". |
| 9 | `FitnessTimerUITests/LanguageLayoutTests.swift:62` | XCTAssertGreaterThan failed: ("97.5") is not greater than ("180.5") - ИНТЕРВАЛЫ has no more room than EMOM |
| 10 | `FitnessTimerUITests/PoseLayoutTests.swift:44` | XCTAssertTrue failed - timer.pause not hittable |
| 11 | `FitnessTimerUITests/LongTextLayoutTests.swift:42` | Failed to get matching snapshots: Timed out while evaluating UI query. |
| 12 | `FitnessTimerUITests/LaunchTests.swift:82` | failed - The phase is Complete, not Work, after 7.0 seconds |
| 13 | `FitnessTimerUITests/LayoutTests.swift:120` | Failed to get background assertion for target app with pid 4342: No failure details provided |
| 14 | `FitnessTimerUITests/LaunchTests.swift:89` | Failed to tap "timer.pause" Button: No matches found for Elements matching predicate '"timer.pause" IN identifiers' from input {(     Button, identifier: 'timer.restart', label: 'GO AGAIN',     Button, identifier: 'timer.reset', label: 'Edit workout' )} |
| 15 | `FitnessTimerUITests/CueControlTests.swift:20` | failed - The phase is Get ready, not Work, after 8.0 seconds |
| 16 | `FitnessTimerUITests/LanguageLayoutTests.swift:62` | XCTAssertGreaterThan failed: ("93.0") is not greater than ("184.0") - INTERVALLES has no more room than EMOM |
| 17 | `FitnessTimerUITests/LanguageLayoutTests.swift:62` | XCTAssertGreaterThan failed: ("97.5") is not greater than ("185.5") - ИНТЕРВАЛЫ has no more room than EMOM |
| 18 | `FitnessTimerUITests/HelpLinksTests.swift:13` | XCTAssertTrue failed - help.tv is missing |
| 19 | `FitnessTimerUITests/LayoutTests.swift:120` | Failed to get background assertion for target app with pid 4505: No failure details provided |
| 20 | `FitnessTimerUITests/LayoutAssertions.swift:63` | Asynchronous wait failed: Exceeded timeout of 15 seconds, with unfulfilled expectations: "Expect predicate `BLOCKPREDICATE(0x107f3a040)` for object "timer.pause" Button". |
| 21 | `FitnessTimerUITests/LayoutTests.swift:131` | Asynchronous wait failed: Exceeded timeout of 3 seconds, with unfulfilled expectations: "Expect predicate `isHittable == 1` for object "timer.pause" Button". |
| 22 | `FitnessTimerUITests/LaunchTests.swift:82` | failed - The phase is Complete, not Work, after 7.0 seconds |
| 23 | `FitnessTimerUITests/LanguageLayoutTests.swift:31` | Failed to get matching snapshots: Timed out while evaluating UI query. |
| 24 | `FitnessTimerUITests/LaunchTests.swift:82` | failed - The phase is Complete, not Work, after 7.0 seconds |
| 25 | `FitnessTimerUITests/SpanishLocalizationTests.swift:50` | failed - The phase is Trabajo, not Prepárate, after 3.0 seconds |
| 26 | `FitnessTimerUITests/PresetTests.swift:68` | XCTAssertTrue failed |
| 27 | `FitnessTimerUITests/DurationWheelTests.swift:24` | XCTAssertEqual failed: ("nil") is not equal to ("Optional("05")") |
| 28 | `FitnessTimerUITests/LaunchTests.swift:80` | XCTAssertTrue failed |
| 29 | `FitnessTimerUITests/LaunchTests.swift:80` | XCTAssertTrue failed |
| 30 | `FitnessTimerUITests/LaunchTests.swift:89` | Failed to tap "timer.pause" Button: No matches found for Elements matching predicate '"timer.pause" IN identifiers' from input {(     Button, identifier: 'timer.restart', label: 'GO AGAIN',     Button, identifier: 'timer.reset', label: 'Edit workout' )} |
| 31 | `FitnessTimerUITests/LaunchTests.swift:89` | Failed to tap "timer.pause" Button: No matches found for Elements matching predicate '"timer.pause" IN identifiers' from input {(     Button, identifier: 'timer.restart', label: 'GO AGAIN',     Button, identifier: 'timer.reset', label: 'Edit workout' )} |
| 32 | `FitnessTimerUITests/LongTextLayoutTests.swift:54` | Failed to get matching snapshot: No matches found for Elements matching predicate '"timer.pause" IN identifiers' from input {(     Button, identifier: 'timer.restart', label: 'もう一度',     Button, identifier: 'timer.reset', label: 'ワークアウトを編集' )} |
| 33 | `FitnessTimerUITests/LayoutTests.swift:51` | failed - The phase is Get ready, not Work, after 8.0 seconds |
| 34 | `FitnessTimerUITests/CueControlTests.swift:21` | XCTAssertTrue failed |
| 35 | `FitnessTimerUITests/HelpLinksTests.swift:41` | XCTAssertTrue failed |
| 36 | `FitnessTimerUITests/LanguageLayoutTests.swift:62` | XCTAssertGreaterThan failed: ("93.0") is not greater than ("165.0") - INTERVALLES has no more room than EMOM |
| 37 | `FitnessTimerUITests/LayoutAssertions.swift:63` | Asynchronous wait failed: Exceeded timeout of 15 seconds, with unfulfilled expectations: "Expect predicate `BLOCKPREDICATE(0x10f6016b0)` for object "help.privacy" Any". |
| 38 | `FitnessTimerUITests/LongTextLayoutTests.swift:54` | Failed to get matching snapshot: No matches found for Elements matching predicate '"timer.pause" IN identifiers' from input {(     Button, identifier: 'timer.restart', label: 'NOCHMAL',     Button, identifier: 'timer.reset', label: 'Workout bearbeiten' )} |
| 39 | `FitnessTimerUITests/DurationWheelTests.swift:57` | XCTAssertTrue failed - minute wheel did not reach 0 |
| 40 | `FitnessTimerUITests/LaunchTests.swift:34` | Failed to tap "round.add" Button: No matches found for Elements matching predicate '"round.add" IN identifiers' from input {(     Button, identifier: 'timer.restart', label: 'GO AGAIN',     Button, identifier: 'timer.reset', label: 'Edit workout' )} |
| 41 | `FitnessTimerUITests/CueControlTests.swift:22` | Failed to tap "haptics.toggle" Button: No matches found for Elements matching predicate '"haptics.toggle" IN identifiers' from input {(     Button, identifier: 'timer.restart', label: 'GO AGAIN',     Button, identifier: 'timer.reset', label: 'Edit workout' )} |
| 42 | `UITestSupport/XCUIApplication+CleanStore.swift:46` | Failed to get matching snapshot: Timed out while evaluating UI query. |
| 43 | `FitnessTimerUITests/LayoutAssertions.swift:63` | Asynchronous wait failed: Exceeded timeout of 15 seconds, with unfulfilled expectations: "Expect predicate `BLOCKPREDICATE(0x109f131e0)` for object "timer.pause" Button". |
| 44 | `FitnessTimerUITests/LanguageLayoutTests.swift:62` | XCTAssertGreaterThan failed: ("93.0") is not greater than ("189.0") - INTERVALLES has no more room than EMOM |
| 45 | `FitnessTimerUITests/LaunchTests.swift:33` | failed - The phase is Complete, not Work, after 6.0 seconds |
| 46 | `FitnessTimerUITests/LongTextLayoutTests.swift:54` | Failed to get matching snapshot: No matches found for Elements matching predicate '"timer.pause" IN identifiers' from input {(     Button, identifier: 'timer.restart', label: 'ЕЩЁ РАЗ',     Button, identifier: 'timer.reset', label: 'Изменить тренировку' )} |
| 47 | `FitnessTimerUITests/LayoutAssertions.swift:63` | Asynchronous wait failed: Exceeded timeout of 15 seconds, with unfulfilled expectations: "Expect predicate `BLOCKPREDICATE(0x10a8c27f0)` for object "timer.pause" Button". |
| 48 | `FitnessTimerUITests/LayoutTests.swift:133` | failed - The phase is Work, not Work, after 8.0 seconds |
| 49 | `FitnessTimerUITests/LanguageLayoutTests.swift:62` | XCTAssertGreaterThan failed: ("97.5") is not greater than ("161.5") - ИНТЕРВАЛЫ has no more room than EMOM |
| 50 | `FitnessTimerUITests/LanguageLayoutTests.swift:18` | Failed to get background assertion for target app with pid 3522: No failure details provided |
| 51 | `FitnessTimerUITests/DurationWheelTests.swift:57` | XCTAssertTrue failed - minute wheel did not reach 1 |
| 52 | `FitnessTimerUITests/PersistenceTests.swift:39` | Failed to get matching snapshots: Timed out while evaluating UI query. |

## Build 127

Revision `1ce9a29`; External TestFlight run `370ed630-05f8-4059-acb6-732b9425cc8e`. Archive and Watch tests succeeded. Final workflow status ERRORED, finished2026-11-20 at18:29:41UTC. iOS reported the following failures; its detailed SE bundle was never published at the inspected endpoint. Evidence is retained in `.build/cloud-127/`.

| Destination | Test | Reported failure | Investigation |
| --- | --- | --- | --- |
| iPhone SE (3rd generation) | `PoseLayoutTests.testEveryModeFitsCurrentPose` | `timer.pause not hittable` | Detailed result bundle pending |
| iPhone SE (3rd generation) | `EmomRotationTests.testEmomFitsEveryRotationWithoutScrolling` | Pause hittability wait timed out | Detailed result bundle pending |
| iPhone SE (3rd generation) | `GermanModeLayoutTests.testGermanKeepsEveryModeOnScreen` | Matching snapshots query timed out | Detailed result bundle pending |
| iPad Air 11-inch (M3) | `IntervalsLifecycleTests.testIntervalsCanBeConfiguredStartedPausedAndReset` | Minute wheel did not reach 1 | Recording shows 1 selected; two required accessibility reads exceed the five-second settling budget. Increased only that budget to 15 seconds; five focused native tests pass. |

## Build 128

Revision cb062b3; run4d7f8592-0a11-4129-9420-32133884865f. Three failing functions/four device runs: Intervals lifecycle SE, Spanish accessibility SE, Russian accessibility SE and iPad. Archive and Watch passed. Exact recordings and spindumps are now available in `.build/cloud-128/`.

- Intervals: MainActor blocked for60seconds in synchronous HealthKit authorizationStatus(for:) IPC during WorkoutKeepAlive.begin. Async actor startup/cleanup plus deterministic lifecycle regressions address the production cause.
- Accessibility: Pause initially hittable while layout changes, then below viewport; two separate scan loops emit8downswipes and0upswipes after START. Workouts are still active (AMRAP for Spanish SE/Russian iPad, Intervals for Russian SE). Fixed-time per-workout layout checks, Work-phase synchronization and adaptive scroll direction address the test assumptions. All original assertions remain.

Local validation is in progress; no Cloud success claim follows from source edits alone.
