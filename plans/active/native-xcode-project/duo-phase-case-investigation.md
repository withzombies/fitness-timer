# Interleaved Duo pose-gate investigation

The optional manual Device Hub gate fails the case-sensitive `value == "Work"`
expectation while the timer advances normally. The same app passes the ordinary
automatic pose test and English/Spanish phase-value tests unchanged. A general
production casing defect has not been established; no production fix is claimed.

## Reproduction and direct evidence

The first archived-source run used `.build/Verification076ca81`, result
`DuoClosed076.xcresult`, and the dedicated Duo simulator
`C522EB99-F4D8-4BC0-8DD3-373C32B2F79E` on special iOS 27.2 runtime `24B91016s`.
Its diagnostics are in `.build/native-migration/duo-closed-076-diagnostics/`.

The runner's accessibility snapshots show phase label/value `GET READY` becoming
`WORK`. Remaining time advances through 30, 29, 28, 27, 26 and 25 seconds; progress
reaches 18%, and Pause remains reachable. No app crash report was recorded. This
contradicts the initial inactive-scene or frozen-countdown hypotheses.

The same manual-gated Work expectation failed with a fresh build from `6c56f59`
(`duo-closed-matrix-fresh.log`). Replacing the external AX button action with a
grounded coordinate tap also failed (`duo-closed-coordinate.log`). Neither result
is counted as a passing validation.

## Controlled comparisons

- `TimerDisplay.swift` is identical in the archived and fresh builds. Both lack
  English Localizable.strings and use key fallback; both Spanish catalogs map
  Work → Trabajo, Paused → En pausa and Get ready → Prepárate.
- Fresh live-clock `PhaseAccessibilityTests` passed English and Spanish values
  across all four modes and paused states without a production change
  (`PhaseLiveRed.xcresult`: 22.293s and 23.274s). Repeated Intervals selection also
  passed (`PhaseReselectionRed.xcresult`). Those filenames describe attempted RED
  experiments, not actual failing production regressions.
- An initial frozen-clock version of that diagnostic test failed on its second
  mode because `FrozenTimerClock` stays ticked after reset: subsequent starts take
  their baseline at the fixed target. It cannot drive repeated workouts. The
  checked-in test uses the real timer and a bounded phase predicate.
- Automatic `PoseLayoutTests` passed in 35.586s with the same fresh build
  (`DuoClosedFresh.xcresult`). That test already includes the haptic-hardware
  argument, stepper edits and pinned-region swipe, ruling those out as sufficient
  causes of the manual-only failure.

The remaining manual path adds an EMOM selection, waits for Intervals selection,
and interleaves external Device Hub access/input with the XCTest automation
session. The precise trigger has not been isolated. A concurrent AX-client effect
is a hypothesis, not a proven explanation. Do not change production casing or
weaken the assertion on this evidence alone.

## Verification outcome

The complete native matrix subsequently passed with each Device Hub preset and
rotation selected before launching the unchanged automatic pose test. No external
Device Hub interaction occurred during those test invocations. All twelve native
cases passed, with 48 mode-layout attachments and no skips; see
`duo-matrix-verification.md`. No retry, timeout increase, test exclusion or
production workaround was introduced for this experiment. The optional
interleaved manual gate remains an unresolved diagnostic limitation.

## Implementation study

Before considering a production change, read these complete primary Apple API
guides and compared TimerDisplay, WorkoutView preparation/completion and the
watch readout:

- [textCase](https://developer.apple.com/documentation/swiftui/environmentvalues/textcase)
- [Locale-aware uppercasing](https://developer.apple.com/documentation/foundation/nsstring/uppercased(with:))
- [accessibilityValue](https://developer.apple.com/documentation/swiftui/view/accessibilityvalue(_:))

The failed run raised a question about `.textCase(.uppercase)` affecting semantic
values, but the controlled passing comparisons do not support a universal defect
in that modifier. Production code was left unchanged.
