# Context

## Study (2026-10-31)
From `docs/research/features/watch-double-tap.md`, read again for this task:
- Apple, "Enabling the double-tap gesture on Apple Watch" and `handGestureShortcut(_:isEnabled:)`: one primary action
  per scene; the HIG asks for the most common button and no primary action in list views.
- Apple Timer and Stopwatch: Double Tap pauses and resumes (Apple Newsroom, watchOS 10.1).
- crmitchelmore/justspeaktoit (record/stop button) and alexey1312/reachy-mini-swift PR #220 (Smart Stack Stop button)
  mark a single control with `.handGestureShortcut(.primaryAction)`.

## Decisions
- Completed screen: "Edit workout" (Reset) is primary, as in the research table. "Go again" stays one tap away.
- Preparing lead-in: Pause. Paused: Resume. AMRAP running: Add Round. Rest mode work phase: Start Rest.
- Controls page (`WatchControlsView`, a list): no primary action, so Double Tap scrolls as the HIG expects.

## Simulator finding
`XCUIDevice.shared.perform(handGesture: .doubleTap)` completes on the watchOS 27.2 Series 12 (46mm) simulator
("Performing double-tap hand gesture"), and Settings > Gestures is on. The app installs
`WAGUIPrimaryGestureViewInteraction` and `watchgesturesd` registers DoubleTap requests, but no app reacted in four
flows (setup Start, running Pause, Start Rest, completion), and no gesture delivery appears in the logs.
`watchgesturesd` reports "CMFlickGestureManager is not available" on the simulator. Conclusion: the simulator does not
deliver Double Tap to apps; this is inferred from logs, not documented by Apple. Since 2026-11-02 the simulator test plan
`FitnessTimerWatch` leaves out `WatchDoubleTapTests`, and the device test plan `FitnessTimerWatchDevice` runs its
full assertions on a paired watch. The class has no `XCTSkip`.

## Evidence
- `PrimaryActionTests` (Swift Testing, package and Xcode): every row of the table, the controls page, all modes.
- `WatchWorkoutTests` (9 tests) pass with the modifiers in place: touch behaviour is unchanged.
