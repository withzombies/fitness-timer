# Apple Watch Double Tap primary action

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Done 2026-10-31 (merged; device checks open) | Do | Apple Watch | Small | — | None |

## Executive summary

With a kettlebell in one hand, an athlete taps index finger and thumb together twice. The watch presses the main FIT TMR button for them: Start, Pause, Resume, Add Round or Start Rest. The other hand stays on the bar.

During a set one hand is busy, and the watch screen is small. Today, to pause, count an AMRAP round or start a rest, the person must put something down or touch the screen with a chalky finger. This is a problem for every watch user mid-set, most of all in AMRAP, where each round needs a tap.

We recommend this feature. It is small, needs no permission or new target, and Apple's own Timer and Stopwatch apps already pause and resume with Double Tap, so people expect it. The work is merged to `main`. It still needs a check on a real watch, and its gesture UI test skips on the simulator, which breaks the project's no-skip rule (see the technical plan).

The largest risk is reliability while the arm moves. The gesture works only on Apple Watch Series 9 and later and Ultra 2 and later. The watch simulator does not deliver the gesture to apps, so the gesture itself is not yet proven on hardware. Every button still works by touch, so the risk is low.

## Design guidance

- **Where it appears.** Everywhere in the watch workout flow, with no new screen. The person controls the gesture in the watch Settings > Gestures. When the gesture fires, the system briefly highlights the button that it pressed; FIT TMR adds no extra feedback.
- **States.** Exactly one button is the primary action on each screen:

| Screen state | Double Tap presses | Why |
| --- | --- | --- |
| Before start (setup) | Start | The only reason to be on this screen. |
| Preparing (3-second lead-in) | Pause | The person may want to stop a wrong start. |
| Running, EMOM or Intervals | Pause | The most common action while the clock runs. |
| Running, AMRAP | Add Round | The most common action in AMRAP. |
| Running, REST mode, work phase | Start Rest | The person finished the set. |
| Running, REST mode, rest phase | Pause | Rest counts down by itself. |
| Paused | Resume | The way back to the workout. |
| Finished | Edit workout | Returns to setup. "Go again" stays one tap away. |
| Controls page (list) | Nothing | Double Tap scrolls the list, as Apple expects. |
| Unavailable (older watch, or gesture off) | Nothing | All buttons work by touch as before. |

- **Copy.** No new button text. The labels are the existing Start, Pause, Resume, Add round, Start Rest and Edit workout, which already have reviewed translations in all 11 languages. An optional help line on the Help and Privacy screen is a draft and needs a reviewed translation (check each one against Apple's own name for the gesture in that language):

| English | de | es | fr | it | ja | ko | pt-BR | ru | zh-Hans | zh-Hant |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Double-tap your index finger and thumb to press the main button. | Tippe zweimal mit Zeigefinger und Daumen, um die Haupttaste zu drücken. | Toca dos veces con el índice y el pulgar para pulsar el botón principal. | Touchez deux fois votre pouce avec l’index pour appuyer sur le bouton principal. | Tocca due volte il pollice con l’indice per premere il pulsante principale. | 人差し指と親指を2回タップすると、メインのボタンを押せます。 | 검지와 엄지를 두 번 맞대면 주 버튼이 눌립니다. | Toque duas vezes o indicador no polegar para apertar o botão principal. | Дважды коснитесь указательным пальцем большого, чтобы нажать главную кнопку. | 食指和拇指轻点两下即可按下主按钮。 | 食指和拇指輕點兩下即可按下主按鈕。 |

- **Visual language.** No change. The primary buttons keep their current look: orange `#FF6B1A` tint on the near-black `#0B0B0C` screen, and chalk `#F4F2EE` or near-black ink on the orange work and blue `#4DA3FF` rest screens in Intervals. The system highlight follows the button shape.
- **Accessibility.** VoiceOver users keep the same labels. Apple's AssistiveTouch on the watch has its own hand gestures; Double Tap does not replace it. Large text must not push the pinned action bar off screen, because Double Tap only presses a button that is visible. The existing test `testAccessibilityEditorAndPrimaryActionRemainReachable` covers this.
- **iPhone, iPad and Apple Watch.** Apple Watch only. iPhone and iPad have no Double Tap. A matching keyboard shortcut on iPad could reuse the same state table later; it is out of scope.
- **What not to do.** Do not make Reset or Edit workout primary during a run; a false gesture would lose the workout. Do not mark a button on a list or scroll screen. Do not mark two buttons at once. Do not add a custom animation or sound for the gesture. Do not hide any button because Double Tap exists.
- **Human Interface Guidelines:** [Gestures, watchOS double tap](https://developer.apple.com/design/human-interface-guidelines/gestures).

## Background

### What this feature enables

- An athlete does a 12-minute AMRAP of kettlebell swings and burpees. At the end of each round, still holding the kettlebell, they double-tap. The round count goes up by one.
- A lifter rests between heavy squat sets in REST mode. They re-rack the bar, step out, and double-tap. Rest starts. When the rest ends, the next set starts by itself.
- An athlete in an EMOM must stop for a moment to fix a collar on the bar. One hand holds the plate; they double-tap to pause, then double-tap again to resume.

**How the Apple technology works.** *Double Tap* is a hand gesture: the person taps index finger and thumb together twice. The watch detects it with its sensors. The system then presses the app's *primary action*, one button that the app marks for the current screen. The system briefly highlights that button so the person sees what happened. Only one primary action can be active at a time. If the screen has no primary action, Double Tap scrolls a list or moves through vertical pages instead. Apps can use it since watchOS 11. *Wrist Flick* (watchOS 26) is a different gesture that only the system uses: it dismisses notifications and returns to the watch face. Apps cannot use it.

### How other apps do it

- **Apple Timer and Stopwatch.** MacRumors lists what Double Tap does in Apple's apps: in Timer, "Pause, resume, and end a timer"; in Stopwatch, "Stop and resume the stopwatch". It does not work in Low Power Mode, Sleep Focus, Theater Mode or Water Lock. *What works:* the gesture presses the obvious button for the current state. *Copy:* Pause while running, Resume while paused.
- **Apple Workout app.** Apple's support page names Double Tap only to mark a segment, and pausing uses a swipe or the side button with the Digital Crown. Search results quote Tom's Guide as saying that Double Tap cannot pause a workout during an active session, because the watch could not tell the gesture apart from movement. We could not open that article, so this is not verified. *Lesson:* during exercise, a false or missed gesture is possible. FIT TMR keeps every button tappable, and no destructive action is primary.
- **Atlon WOD Timer (CrossFit timer).** Its App Store page says rounds can be counted with "a double tap of your fingers on supported watches." *What works:* the same choice as ours for AMRAP: the gesture adds a round. *Copy:* Add Round as the AMRAP primary action.
- **Zenitizer and Chronicling (third-party apps).** The MacStories watchOS 11 review says that in Zenitizer "Double Tap now works within the app to quickly start or stop a meditation", and that Chronicling uses Double Tap "to log the event that's currently on-screen". *What works:* one gesture for the one main action of a timer-like app. *Copy:* Start on the setup screen.
- **Just Speak To It (open-source app).** A public issue in its repository says the watch app marks its record/stop button as the primary action, guarded for watchOS 11. The issue also says that no device test was done. *Lesson:* the code is one line, but the proof needs a real watch.

**Lessons for FIT TMR**

- Make the most common action in each state primary, as Apple's apps do.
- Count AMRAP rounds with the gesture; another CrossFit timer does the same.
- Never make a destructive action primary while the workout runs.
- Plan a device check; the simulator and code review do not prove the gesture.

### Why we would do it

- A person mid-set cannot always reach the screen with the other hand. Double Tap is one-handed.
- People already know the gesture from Apple's Timer and Stopwatch.
- Apple's guidance says to choose "the button that people use most commonly as the primary action in a view". FIT TMR has an obvious one in every state.
- The system highlights the pressed button, so no custom feedback is needed.
- No entitlement, no Info.plist key, no new target. The choice of button is a pure function that unit tests cover.

### Why we might not

- Only Apple Watch Series 9 and later and Ultra 2 and later support the gesture. SE models do not. The feature adds to the app; nothing changes on other watches.
- Apple's guidance says not to set a primary action in views with lists, scroll views or vertical tabs. The running screen uses vertical pages, and the setup screen is a list with a pinned Start button. The system order is primary action, then scroll view, then vertical paging, so Double Tap stops paging while a primary action is on. The pinned bar is outside the pages, and the controls page is still reachable by swipe and by the toolbar button. We accept this trade-off; check it on hardware.
- Press reports say the gesture is less reliable while the arm moves. FIT TMR runs no workout session, so the system does not turn the gesture off, but accuracy during exercise is unknown.
- The watchOS 27.2 simulator does not deliver Double Tap to apps (inferred from system logs on the branch, not documented by Apple). Automated tests of the gesture can only run on a paired watch.

### How it fits FIT TMR today

On `main` (this is not the branch):

- `FitnessTimerWatch/WatchTimerRootView.swift` contains `WatchWorkoutView` with the setup screen (a `List` of fields and a pinned Start button, `timer.start`) and the completed screen ("Go again", `timer.restart`, and "Edit workout", `timer.reset`, in a `ScrollView`).
- `FitnessTimerWatch/WatchRunningView.swift` shows the running screen: a `TabView` with `.verticalPage` style (page 0 the timer, page 1 the controls) and a pinned action bar with Add Round (`round.add`), Start Rest (`timer.startRest`) and Pause/Resume (`timer.pause` / `timer.resume`).
- `FitnessTimerWatch/WatchControlsView.swift` is the controls page, a `List` with sound, haptics, Remove a round and Reset.
- `FitnessTimerWatchUITests/WatchWorkoutTests.swift` uses these accessibility identifiers.
- `main` has `PrimaryAction` in `FitnessTimer/Domain/PrimaryAction.swift` and `.handGestureShortcut(.primaryAction)` on the watch screens.

## Technical plan

### What was built

Merged to `main` on 2026-10-31 from branch `feature/watch-double-tap` (rebased; the branch is deleted). It adds:

- `FitnessTimer/Domain/PrimaryAction.swift`: `nonisolated enum PrimaryAction: Sendable { case togglePause, addRound, startRest }` with `static func resolve(status: SessionStatus, mode: WorkoutMode, phase: TimerPhase, isControlsPage: Bool) -> PrimaryAction?`. It chooses the control on the running screen only. It is pure and lives in Domain, so the iOS tests, the watch tests and `swift test` all cover it. It returns `nil` before the start, after the end and on the controls page; the setup and finished screens mark their buttons directly.
- `FitnessTimerTests/PrimaryActionTests.swift`: table-driven tests for every row of the state table, the controls page and all modes.
- `FitnessTimerWatch/WatchTimerRootView.swift`: `.handGestureShortcut(.primaryAction)` on Start in setup and on "Edit workout" in the completed screen.
- `FitnessTimerWatch/WatchRunningView.swift`: a `primary` property that calls `PrimaryAction.resolve(status:mode:phase:isControlsPage: page == 1)`, and `.handGestureShortcut(.primaryAction, isEnabled:)` on Add Round, Start Rest and Pause/Resume. Only one value is true at a time.
- `FitnessTimerWatch/WatchControlsView.swift`: no change.
- `FitnessTimerWatchUITests/WatchDoubleTapTests.swift`: start, pause and resume; AMRAP rounds; Start Rest; the finish. It uses `XCUIDevice.shared.perform(handGesture: .doubleTap)`.
- `README.md` watch paragraph and the feature index: mention Double Tap and the supported models.
- No `FitnessTimer.xcodeproj/project.pbxproj`, entitlement or Info.plist change. `handGestureShortcut(_:isEnabled:)` is watchOS 11 and later and the minimum is watchOS 26, so no availability check is needed.

Evidence: `PrimaryActionTests` pass in the package and in Xcode. The nine existing `WatchWorkoutTests` pass with the modifiers in place, so touch behaviour is unchanged.

### Open work

1. Decide how to run `WatchDoubleTapTests`. On the branch the class throws `XCTSkip` on the simulator, because the simulator does not deliver the gesture. AGENTS.md says never to skip tests or test platforms. Options: move the class into a device-only test plan under `TestPlans/` that the simulator runs do not include, or delete it and keep the unit tests plus a written device checklist. The class was merged with the skip at the owner's request; this decision is still open.
2. Run the full cloud gate (`Scripts/verify.sh` with both runtimes) on the merged `main`.
3. Run the device checks below on a Series 9 or later, or an Ultra 2 or later, and record the results in `plans/active/watch-double-tap/`.
4. Optional: the help line from Design guidance, with reviewed translations, and a source-strings test pass.

### Verification

- `swiftformat --lint .`, `swiftlint lint --strict`, `Scripts/verify.sh`.
- On a supported watch with Settings > Gestures > Double Tap on: in each state in the table, perform the gesture and confirm the highlighted button and the result.
- On the setup screen, confirm Double Tap presses Start and does not scroll the field list.
- On the controls page, confirm Double Tap scrolls the list.
- Turn Double Tap off in Settings and confirm that every button still works by touch.
- Perform Wrist Flick during a run and confirm that the app returns with the correct elapsed time.
- Check accuracy mid-set, with the arm moving.
- The simulator cannot prove gesture recognition. Report the device check separately.

## Research

### Platform availability

- `View.handGestureShortcut(_:isEnabled:)`: watchOS 11 and later. Only one primary action for each scene. The system resolves it in a leading-to-trailing traversal of the active scene. The gesture fires only when the control is on screen; otherwise the system scrolls toward it one page at a time.
- Controls allowed: buttons, toggles, navigation links, text fields, and widgets or Live Activities in the Smart Stack.
- Priority when a screen has more than one target: primary action, then scroll view, then vertical tab paging.
- Hardware: Apple Watch Series 9 and later, Ultra 2 and later. The gesture came with watchOS 10.1 for Apple's apps; the API for other apps came with watchOS 11.
- `XCUIDevice.perform(handGesture:)`: Xcode 16.3 and later, watchOS 10 and later. `XCUIDeviceHandGesture` has `.doubleTap` and `.flick`. On the watchOS 27.2 Series 12 (46mm) simulator the call completes, but no app reacted, and `watchgesturesd` logs "CMFlickGestureManager is not available" (branch finding).
- Wrist Flick: watchOS 26 on Series 9 and later and Ultra 2 and later; some reports include SE 3. Setting: Settings > Gestures > Wrist Flick. No developer API was found.

### Entitlements, capabilities and Info.plist keys

- None.

### App Review and policy notes

- HIG Gestures: give people more than one way to interact with the app. Keep every button tappable; Double Tap is a shortcut only.
- HIG watchOS double tap: avoid a primary action in list, scroll or vertical tab views; choose the most common button.
- No review guideline names Double Tap.

### Open questions

- How to run the device-only UI test without a skip (see "Work before merge").
- Finished screen: the branch made "Edit workout" primary. "Go again" is the first button on that screen. Confirm with users which one they want most.
- Does Double Tap scroll the setup `List` instead of pressing Start? Check on hardware; if it scrolls, keep the modifier only on the running and finished screens.
- Should iPad gain a matching keyboard shortcut from the same `PrimaryAction` resolver? Out of scope here.

### Sources

- [Enabling the double-tap gesture on Apple Watch (Apple)](https://developer.apple.com/documentation/watchos-apps/enabling-double-tap)
- [handGestureShortcut(_:isEnabled:) (Apple)](https://developer.apple.com/documentation/swiftui/view/handgestureshortcut(_:isenabled:))
- [HandGestureShortcut.primaryAction (Apple)](https://developer.apple.com/documentation/swiftui/handgestureshortcut/primaryaction)
- [HIG: Gestures, watchOS section](https://developer.apple.com/design/human-interface-guidelines/gestures)
- [XCUIDevice.perform(handGesture:) (Apple)](https://developer.apple.com/documentation/xcuiautomation/xcuidevice/perform(handgesture:))
- [XCUIDeviceHandGesture (Apple)](https://developer.apple.com/documentation/xcuiautomation/xcuidevicehandgesture)
- [WWDC24 10205: What's new in watchOS 11 (Double tap at 10:33)](https://developer.apple.com/videos/play/wwdc2024/10205/)
- [Apple Newsroom: double tap available with watchOS 10.1](https://www.apple.com/newsroom/2023/10/apple-watch-double-tap-gesture-now-available-with-watchos-10-1/)
- [Apple Support: Start a workout on Apple Watch](https://support.apple.com/en-us/101171)
- [Apple Developer Forums: Double Tap in the Apple Watch Simulator](https://developer.apple.com/forums/thread/836534)
- [MacRumors: Everything you can do with the Double Tap gesture](https://www.macrumors.com/2023/10/25/watchos-10-1-double-tap-gesture/)
- [MacStories: watchOS 11 review, third-party apps](https://www.macstories.net/stories/watchos-11-the-macstories-review/7)
- [CrossFit & WOD Timer by Atlon on the App Store](https://apps.apple.com/us/app/wodscribe/id1522683306)
- [crmitchelmore/justspeaktoit issue 964](https://github.com/crmitchelmore/justspeaktoit/issues/964)
- [9to5Mac: watchOS 26 Wrist Flick supported models](https://9to5mac.com/2025/06/11/watchos-26-adds-new-wrist-flick-gesture-for-these-apple-watch-models/)
- [MacRumors: Wrist Flick limited to newer models](https://www.macrumors.com/2025/07/17/new-apple-watch-gesture-watchos-26-newer-models/)
