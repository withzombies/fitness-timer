# Duration wheel for manual time entry

## Context

On iPhone, a tap on a setup card (`edit.work`, `edit.rest`, `edit.rounds`) opens a sheet with a number-pad
`TextField` in raw seconds (`FitnessTimer/Features/WorkoutSetupView.swift`, `editor(_:)`). To enter 1:30 the user types
"90". The field can be empty or out of range, so the draft stores text and the app has error paths for it.

The user approved this design: replace the text field with a **MIN : SEC wheel** that uses each field's step and range,
and one wheel for rounds. No slider (120 positions on a phone track is about 3 pt for each step). The ± card buttons stay.
The watch Crown editor stays. The user also asked for a feature research document first.

Work happens in a worktree (`EnterWorktree name: duration-picker`). Commit after each step; push the branch; do not push
`main`.

## Commit 1 — Research document and plan (docs only)

- New `docs/research/features/duration-picker.md`. Use the house order from `plans/archive/feature-research-docs/plan.md`:
  status table (Status / Recommendation: Do / Platforms: iPhone, iPad / Effort: Small / Depends on: — / Product
  constraint: None) → Executive summary (no code) → Design guidance (states table per mode: columns, steps, snapping;
  copy "Minutes" / "Seconds" with all 11 translations; Barlow readout; VoiceOver; HIG Pickers link) → Background (what it
  enables, how others do it, why / why not, fit today) → Technical plan → Research (sources from the previous turn:
  HIG Pickers, `UIDatePicker.minuteInterval`, mac-gallagher/DurationPicker, SAP DurationPicker, Calgary slider guidance,
  USWDS time picker, Jolla wheel thread, SwiftUI multi-column picker post; app listings marked as unverified UI).
- Add a row to `docs/research/features/README.md` "Recommended: do next" (or a new in-progress row). No "Decisions
  needed" row: no product constraint changes.
- New `plans/active/duration-picker/{plan.md,context.md,tasks.md}`; same shape as `plans/active/watch-double-tap/`.
  `context.md` records the studied sources.

## Commit 2 — Domain helper (RED → GREEN)

In `FitnessTimer/Domain/WorkoutDraft.swift`, on `WorkoutField` (shared with the watch):

- `func minuteOptions(for: WorkoutMode) -> ClosedRange<Int>` → `range.lowerBound / 60 ... range.upperBound / 60`.
- `func secondOptions(for: WorkoutMode) -> [Int]` → `stride(from: 0, to: 60, by: step)`, empty when `step >= 60` (AMRAP).
- `func clamped(_ value: Int, for: WorkoutMode) -> Int` → round to `step`, clamp to `range`.

Tests first, in `FitnessTimerTests/WorkoutPresentationTests.swift` (parameterized over `WorkoutMode.allCases`):
EMOM work minutes 0…10 and seconds [0,15,30,45]; Intervals seconds every 5; AMRAP no seconds; `clamped(0)` for EMOM → 15;
Intervals `clamped(605)` → 600; `clamped(23)` with step 5 → 25 or 20 (pick rounding, assert it).
Then make `WorkoutDraft.adjust` and the crown binding in `FitnessTimerWatch/WatchFieldEditor.swift` use `clamped` (remove
their duplicated min/max code). Existing `WatchWorkoutTests` must stay green.

## Commit 3 — Wheel replaces the text field

- New `FitnessTimer/Features/DurationWheel.swift`: two `Picker`s, `.pickerStyle(.wheel)`, `.labelsHidden()`, in an
  `HStack` with `Text(verbatim: ":")`. Binding `Int` seconds; setters call `field.clamped`, so an invalid combination
  springs back. Seconds labels use two digits (Foundation `.number.precision(.integerLength(2))`); minutes use
  `ClockText.count`. Caption under each column: "Minutes" / "Seconds". AMRAP shows only the minutes column. Rounds:
  one wheel `1...99`. Large readout above in `TimerTheme.digits` with `ClockText.compact`, spoken value
  `ClockText.spoken`.
- Accessibility: each Picker has a label ("Minutes", "Seconds", field title for rounds) and identifiers
  `setup.<field>.minutes`, `setup.<field>.seconds`, `setup.rounds`.
- `WorkoutSetupView.editor(_:)`: delete the `TextField` and the in-sheet `setup.error` text; show `DurationWheel`.
  Keep `.presentationDetents([.medium, .large])` and the `setup.done` button.
- `FitnessTimer.xcodeproj/project.pbxproj`: add `Features/DurationWheel.swift` to the "Exceptions for FitnessTimer
  folder in FitnessTimerWatch target" list (around line 86) — iPhone only.
- `FitnessTimer/Resources/Localizable.xcstrings`: "Minutes", "Seconds" (check first if keys exist) with reviewed
  translations for de, es, fr, it, ja, ko, pt-BR, ru, zh-Hans, zh-Hant.
- `FitnessTimer/Features/TimerPreviews.swift`: previews for the work wheel (Intervals), AMRAP and rounds.
- `FitnessTimerUITests/LaunchTests.swift`: replace `textFields[...]` + `typeText` in
  `testNewIntervalShowsCountdownBeforeStarting` and `assertModeLifecycle` with
  `app.pickerWheels["setup.work.seconds"].adjust(toPickerWheelValue: "05")` etc. Delete
  `testInvalidInputDisablesStart`: the empty state no longer exists in the UI. Add one test: set EMOM "Every" to 1:30,
  tap Done, assert `edit.work` value "1 minute, 30 seconds" (pin English with `withCleanStore(language:locale:)`).
  If the SwiftUI wheel identifier does not reach `pickerWheels`, fall back to `pickerWheels.element(boundBy:)` scoped to
  the sheet, and say so in `context.md`.

## Commit 4 — Integer draft, delete dead validation

- `WorkoutDraft`: `workSeconds`, `restSeconds`, `rounds` as `Int`; `value(for:)` and `set(_:for:)` (clamps).
  `init(configuration:)` clamps each field, because stored configurations decode without a range check
  (`FitnessTimer/Persistence/WorkoutStore.swift:54`).
- Delete: `setText`, `text(for:)`, `WorkoutField.inputIdentifier`, `WorkoutDraft.validationMessage`, the
  `outOfRange` case, `ConfigurationError.message` and `rangeMessage` (only `validationMessage` uses them — grep again
  first), their catalog strings, the setup-screen `setup.error` label, the `.disabled(draft.validationMessage != nil)`
  on START (`WorkoutSetupView.swift`, `FitnessTimerWatch/WatchTimerRootView.swift:105`), and the "—" fallbacks in
  the field text and spoken value (now one rule: `WorkoutField.text` and `spokenText`).
- Keep the throwing `WorkoutConfiguration.init`. It now throws one `ConfigurationError.outOfRange` for bad stored data.
- Tests: rewrite `WorkoutPresentationTests` text cases to integer cases (clamp on init from an out-of-range
  configuration); delete `invalidTextCannotReusePreviousDuration` and the validation-message assertions in
  `LocalizationTests.swift` (lines ~61 and ~185) — they test deleted behavior; update `TimerIsolationTests.swift:28`.

## Verification

- Each commit: `swiftformat --lint .`, `swiftlint lint --strict`, `python3 Scripts/tests/test_source_strings.py`, and a
  targeted `xcodebuild test -only-testing:FitnessTimerTests/WorkoutPresentationTests` (plus `LaunchTests` for commit 3,
  `LocalizationTests` for commit 4).
- Once at the end: `Scripts/verify.sh` (iOS + watchOS, Debug + Release). Do not repeat full runs.
- Run the app in the simulator; open each mode's editor; check snapping (EMOM 0:00 → 0:15), AMRAP minutes only,
  VoiceOver swipe up/down, accessibility text size (± buttons still reachable).
- Store screenshots: no script references the editor sheet, so no regeneration.
- Push the branch `duration-picker`; offer a draft PR.
