# Apple Watch Double Tap primary action

Double Tap lets a person trigger one on-screen control by tapping index finger and thumb together twice. In watchOS 11 and later an app marks that control with `.handGestureShortcut(.primaryAction)`. FIT TMR has an obvious main action in every state, so the watch app should name it. The change is small, needs no entitlement, and is unit-testable through a pure resolver. Recommendation: **Do, small**. The watchOS 26 Wrist Flick gesture is system-handled and needs no code.

## What

- One primary control per screen state in the watch app:

| State | Primary control | Identifier |
| --- | --- | --- |
| Ready (setup) | Start | `timer.start` |
| Running, EMOM or Intervals | Pause | `timer.pause` |
| Running, AMRAP | Add Round | `round.add` |
| Running, Rest mode, work phase | Start Rest | `timer.startRest` |
| Running, Rest mode, rest phase | Pause | `timer.pause` |
| Preparing (3 s lead-in) | Pause | `timer.pause` |
| Paused | Resume | `timer.resume` |
| Completed | Reset ("Edit workout") | `timer.reset` |

- On the controls page (`WatchControlsView`, a `List`) no control is primary, so Double Tap scrolls the list as the HIG expects.
- Wrist Flick (watchOS 26): the system dismisses notifications, silences alarms and timers, and returns to the watch face. Apps cannot assign it. If it sends FIT TMR to the background, the existing `setForeground(false)` path applies.

## Why

- The HIG says to choose "the button that people use most commonly as the primary action in a view", for example play/pause in media controls. The pinned action bar in `WatchRunningView` is that button.
- A person mid-set cannot always reach the screen with the other hand. Double Tap is one-handed.
- Apple's own Timer and Stopwatch apps pause and resume with Double Tap, so users expect it in a timer.
- The system highlights the control it triggered, so no custom feedback is needed.

## Why not

- Only Apple Watch Series 9 and later and Ultra 2 and later support the gesture. SE models do not. The feature is additive; nothing changes for other watches.
- The HIG advises against a primary action in views with lists, scroll views or vertical tabs. `WatchRunningView` uses a `TabView` with `.verticalPage`, and the setup screen is a `List` plus a pinned Start. The priority order (primary action, then scroll view, then vertical paging) means Double Tap stops paging while a primary is enabled. The pinned bar is outside the `TabView`, and the controls page remains reachable by swipe and by the toolbar button, so this trade-off is acceptable. Verify on hardware.
- Press reports say the gesture is less reliable while the arm is moving. FIT TMR runs no `HKWorkoutSession`, so the system does not disable the gesture, but accuracy during exercise is unknown.
- Simulator support for the gesture must be confirmed on the Series 12 simulator used by `Scripts/verify.sh`.

## How

### Changes to this repository

- `FitnessTimer/Domain/PrimaryAction.swift` (new): `enum PrimaryAction: Sendable { case start, pause, resume, addRound, startRest, reset }` with `static func resolve(status: SessionStatus, mode: WorkoutMode, phase: TimerPhase, isControlsPage: Bool) -> PrimaryAction?`. It is pure and lives in Domain so both test bundles and `swift test` cover it. It returns `nil` on the controls page.
- `FitnessTimerWatch/WatchTimerRootView.swift`: in `WatchWorkoutView.setup`, add `.handGestureShortcut(.primaryAction)` to the Start button. In `completion`, add it to the "Edit workout" button.
- `FitnessTimerWatch/WatchRunningView.swift`: compute `let primary = PrimaryAction.resolve(status: session.status, mode: mode, phase: snapshot.phase, isControlsPage: page == 1)`. On each button in `actions`, add `.handGestureShortcut(.primaryAction, isEnabled: primary == .pause)` and so on. Only one value is `true` at a time, so the scene keeps one primary.
- `FitnessTimerWatch/WatchControlsView.swift`: no modifier.
- `FitnessTimerTests/PrimaryActionTests.swift` (new): table-driven tests over the mapping above.
- `FitnessTimerWatchUITests/WatchWorkoutTests.swift`: add a Double Tap flow using `XCUIDevice.shared.perform(handGesture: .doubleTap)`.
- `README.md` watch paragraph: mention Double Tap and the supported models.
- No `FitnessTimer.xcodeproj/project.pbxproj`, entitlement or Info.plist change. `handGestureShortcut(_:isEnabled:)` is watchOS 11+, and the minimum is 26.0, so no availability check is needed.

### Steps

1. RED: write `PrimaryActionTests` with one `#expect` per table row, including `isControlsPage: true` returning `nil` and `.preparing` returning `.pause`. GREEN: implement `resolve`. REFACTOR: none.
2. RED: in `WatchWorkoutTests`, launch, tap `mode.emom`, call `XCUIDevice.shared.perform(handGesture: .doubleTap)`, and assert `timer.pause` exists. Perform again and assert `timer.resume`. Perform again and assert `timer.pause`. GREEN: add the modifiers in `WatchWorkoutView` and `WatchRunningView`.
3. RED: an AMRAP flow. Start, wait for the Work phase, perform Double Tap, and assert `round.add` has value `"1"`. GREEN: the `isEnabled` expression for Add Round.
4. RED: a Rest mode flow. Start, perform Double Tap in the work phase, and assert `timer.phase` becomes "Rest". GREEN: the `isEnabled` expression for Start Rest.
5. Add the completion case to `testCompletionRestartsAndReturnsToSetup`: after "Complete", perform Double Tap and assert `timer.start` exists.
6. If `perform(handGesture:)` does not work in the simulator, keep the unit tests, mark the UI tests with a clear `XCTSkip` reason, and record the hardware check. Do not weaken the assertions.

### Verification

- Run `Scripts/verify.sh`.
- On a Series 9 or later, or Ultra 2 or later, with Settings > Gestures > Double Tap on: in each state in the table, perform the gesture and confirm the highlighted control and the result.
- On the controls page, confirm Double Tap scrolls the list.
- Turn Double Tap off in Settings and confirm the buttons still work by touch.
- Perform Wrist Flick during a run and confirm the app returns with correct elapsed time.
- The simulator cannot prove gesture recognition on hardware. Report the device check separately.

## Research

### Platform availability

- `View.handGestureShortcut(_:isEnabled:)`: watchOS 11+. The target is "resolved in a leading-to-trailing traversal of the active scene". Only one primary action per scene. The gesture fires only when the control is on screen; otherwise the system scrolls toward it one page at a time.
- Controls allowed: buttons, toggles, navigation links, text fields, and widgets or Live Activities in the Smart Stack.
- Hardware: Apple Watch Series 9 and later, Ultra 2 and later (HIG specifications table). Introduced with watchOS 10.1 for system apps; third-party API from watchOS 11.
- `XCUIDevice.perform(handGesture:)`: Xcode 16.3+, watchOS 10+. `XCUIDeviceHandGesture` has `.doubleTap` and `.flick`.
- Wrist Flick: watchOS 26 on Series 9 and later and Ultra 2 and later; some reports include SE 3. Setting: Settings > Gestures > Wrist Flick. No developer API was found.

### Entitlements, capabilities and Info.plist keys

- None.

### App Review and policy notes

- HIG Gestures: "Give people more than one way to interact with your app." Keep every button tappable; Double Tap is a shortcut only.
- HIG watchOS Double Tap: avoid a primary action in list, scroll or vertical tab views; choose the most common button.
- No review guideline names Double Tap.

### Comparable implementations

- Apple Timer and Stopwatch apps: Double Tap pauses and resumes, and stops the timer alarm. https://www.apple.com/newsroom/2023/10/apple-watch-double-tap-gesture-now-available-with-watchos-10-1/
- crmitchelmore/justspeaktoit: the watch app marks its record/stop button with `.handGestureShortcut(.primaryAction)`, guarded for watchOS 11. https://github.com/crmitchelmore/justspeaktoit/issues/964
- alexey1312/reachy-mini-swift PR #220: a Stop button on the Smart Stack Live Activity card is the single primary action; verified on a paired watch. https://github.com/alexey1312/reachy-mini-swift/pull/220

### Open questions

- Completed state: the brief names Reset. "Go again" is the first button on that screen. Decide which one users want most.
- Does Double Tap scroll the setup `List` instead of pressing Start when the list has focus? Verify on hardware; if so, keep the modifier only on the running screen.
- Does the watchOS 26 simulator honor `perform(handGesture: .doubleTap)`? A developer forum thread reported that the gesture could not be simulated. Unknown; run step 2 first.
- Should iOS gain a matching keyboard shortcut from the same `PrimaryAction` resolver? Out of scope here.

### Sources

- [Enabling the double-tap gesture on Apple Watch (Apple)](https://developer.apple.com/documentation/watchos-apps/enabling-double-tap)
- [handGestureShortcut(_:isEnabled:) (Apple)](https://developer.apple.com/documentation/swiftui/view/handgestureshortcut(_:isenabled:))
- [HandGestureShortcut.primaryAction (Apple)](https://developer.apple.com/documentation/swiftui/handgestureshortcut/primaryaction)
- [Gestures, watchOS section (HIG)](https://developer.apple.com/design/human-interface-guidelines/gestures#watchOS)
- [XCUIDevice.perform(handGesture:) (Apple)](https://developer.apple.com/documentation/xcuiautomation/xcuidevice/perform(handgesture:))
- [XCUIDeviceHandGesture (Apple)](https://developer.apple.com/documentation/xcuiautomation/xcuidevicehandgesture)
- [WWDC24 10205: What's new in watchOS 11 (Double tap at 10:33)](https://developer.apple.com/videos/play/wwdc2024/10205/)
- [Apple Newsroom: double tap available with watchOS 10.1](https://www.apple.com/newsroom/2023/10/apple-watch-double-tap-gesture-now-available-with-watchos-10-1/)
- [Apple Developer Forums: Double Tap in the Apple Watch Simulator](https://developer.apple.com/forums/thread/836534)
- [9to5Mac: watchOS 26 Wrist Flick supported models](https://9to5mac.com/2025/06/11/watchos-26-adds-new-wrist-flick-gesture-for-these-apple-watch-models/)
- [MacRumors: Wrist Flick limited to newer models](https://www.macrumors.com/2025/07/17/new-apple-watch-gesture-watchos-26-newer-models/)
