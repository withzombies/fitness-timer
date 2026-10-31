# Live Activities

A Live Activity shows the running workout on the Lock Screen, in the Dynamic Island, in StandBy, in CarPlay, on a paired Mac and in the Apple Watch Smart Stack. The system renders a countdown by itself from a date range, so the digits move while FIT TMR is suspended. Recommendation: **Do**. This changes the "foreground only" product constraint and adds a widget extension target. Label it as a product decision.

## What

- A new widget extension target hosts the Live Activity views (ActivityKit + WidgetKit).
- `TimerSession` starts, updates and ends one `Activity<WorkoutActivityAttributes>` for the current workout.
- The content state carries the phase, the round, the phase end `Date` and the workout end `Date`. The views use `Text(timerInterval:pauseTime:countsDown:showsHours:)` so the countdown runs without updates.
- `.supplementalActivityFamilies([.small])` adds a compact layout for the Apple Watch Smart Stack and CarPlay.
- Buttons for Pause, Resume and Add round use `LiveActivityIntent` (iOS 17+).

## Why

- People lock the phone during a workout. The Live Activity keeps the time visible.
- The digits stay correct while the app is suspended, because the system renders the timer from `Date` values.
- One Live Activity reaches five surfaces. No watch code is needed for the Smart Stack mirror (iOS 18 / watchOS 11+).
- AlarmKit countdowns require a widget extension with an `ActivityConfiguration` (see `alarmkit.md`). This work is a prerequisite.

## Why not

- A Live Activity cannot change its own content. The content state is fixed between updates. When the app is suspended, the view cannot move from "Work, round 3" to "Rest, round 3" by itself. There is no local future scheduling. Only an app-side `update(_:)` or an ActivityKit push notification changes the state. FIT TMR has no server, so the phase label goes stale after the next boundary. The time-to-boundary countdown stops at 0:00 and the workout-remaining countdown stays correct.
- A Live Activity plays no sound. Audible cues need `background-cues.md` or `alarmkit.md`.
- `LiveActivityIntent` runs in the app process. If the system terminated the app, the intent relaunches it headless. `TimerSession` state is in memory only, so Pause from the Lock Screen has no session to pause. Persisting the session is a second product decision.
- Maximum 8 hours active, then the system ends it. `WorkoutConfiguration.totalSeconds` allows longer workouts.
- New target and new signing in Xcode Cloud (`docs/xcode-cloud.md`).

## How

### Changes to this repository

- `FitnessTimer.xcodeproj/project.pbxproj`: add target `FitnessTimerWidgets` (new), iOS app extension, bundle ID `dev.aquilon.fitnesstimer.widgets`, checked-in extension Info.plist with `NSExtension.NSExtensionPointIdentifier` = `com.apple.widgetkit-extension`. Sources: `FitnessTimerWidgets/` (new), `FitnessTimer/LiveActivity/WorkoutActivityAttributes.swift` (new), `FitnessTimer/Features/TimerTheme.swift`, `FitnessTimer/Resources/Fonts` with `UIAppFonts`. Embed the extension in `FitnessTimer` and add it to the shared scheme build action.
- `FitnessTimer.xcodeproj/project.pbxproj`, target `FitnessTimer`: add `NSSupportsLiveActivities: true` to the checked-in app Info.plist. Remove `LM_SKIP_METADATA_EXTRACTION = YES` because the app now defines App Intents.
- App Group: not required for a plain Live Activity, because the content state carries all data. Create checked-in entitlements files under `Configuration/` with `com.apple.security.application-groups` containing `group.dev.aquilon.fitnesstimer` and set each target’s `CODE_SIGN_ENTITLEMENTS` only if the extension must read state outside the content state. Keep it out of the first slice.
- `FitnessTimer/LiveActivity/WorkoutActivityAttributes.swift` (new): `struct WorkoutActivityAttributes: ActivityAttributes` with `ContentState { phase: TimerPhase; round: Int; totalRounds: Int; phaseStart: Date; phaseEnd: Date?; workoutEnd: Date?; pausedAt: Date?; countedRounds: Int }`. Keep it under 4 KB. Exclude every file in this directory from `FitnessTimerWatch` through synchronized-folder membership exceptions; ActivityKit is not on watchOS.
- `FitnessTimer/Timing/TimerDependencies.swift`: add `@MainActor protocol WorkoutActivityControlling { func start(_ state: WorkoutActivityState) ; func update(_ state: WorkoutActivityState); func end() }`. `WorkoutActivityState` is a pure `Sendable` struct in `FitnessTimer/Timing/` so the watch target still compiles. The watch injects a no-op.
- `FitnessTimer/Services/LiveActivityController.swift` (new, iOS only): adapts the protocol to `Activity.request(attributes:content:pushType:)`, `update(_:)` and `end(_:dismissalPolicy:)`. Sets `staleDate` to the next boundary. Ends stale activities from a previous launch via `Activity<WorkoutActivityAttributes>.activities`.
- `FitnessTimer/Timing/TimerSession.swift`: call the controller in `start`, `pause`, `resume`, `reset`, `startRest`, `addRound`, `removeRound` and when `reconcile` crosses a phase boundary or reaches `.completed`.
- `FitnessTimer/Services/WorkoutActivityIntents.swift` (new): `PauseWorkoutIntent`, `ResumeWorkoutIntent`, `AddRoundIntent` conforming to `LiveActivityIntent`. Each calls the shared `TimerSession`. This needs a `@MainActor` accessor to the session created in `FitnessTimer/App/FitnessTimerApp.swift`.
- `FitnessTimerWidgets/WorkoutLiveActivity.swift` (new): `ActivityConfiguration(for: WorkoutActivityAttributes.self)`, `DynamicIsland` regions, `.supplementalActivityFamilies([.small])`, `@Environment(\.activityFamily)`, `@Environment(\.isActivityFullscreen)` for StandBy, `@Environment(\.isDynamicIslandLimitedInWidth)` for iPhone Duo and landscape, `@Environment(\.isLuminanceReduced)` for Always On.
- `FitnessTimerTests/WorkoutActivityStateTests.swift` (new) and additions to `FitnessTimerTests/TimerSessionTests.swift`.

### Steps

1. RED: in `WorkoutActivityStateTests.swift`, test `WorkoutActivityState(snapshot:configuration:now:status:)` for an Intervals workout at elapsed 35 s. Assert `phase == .rest`, `phaseEnd == now + 25 s`, `workoutEnd == now + (270 - 32) s`, `pausedAt == nil`. Add a case for Rest mode work phase: `phaseEnd == nil`.
2. GREEN: implement the pure struct in `FitnessTimer/Timing/WorkoutActivityState.swift` (new) from `TimerSnapshot.remainingSeconds` and `workoutRemainingSeconds`.
3. RED: in `TimerSessionTests.swift`, inject a `FakeActivityController` that records calls. Assert `start` records one `start`, `pause` records an `update` with `pausedAt != nil`, `reset` records `end`, and a boundary crossing records an `update` with the new phase.
4. GREEN: add the protocol and the calls in `TimerSession`. Keep calls out of the 50 ms refresh path unless the `phaseIndex` changed.
5. REFACTOR: move the boundary detection into one private method shared with cue emission.
6. Add the widget target, the attributes and the views. Build with `Scripts/verify.sh`.
7. RED: intents. Test `PauseWorkoutIntent().perform()` pauses the injected session (`status == .paused`).
8. GREEN: implement intents; wire `Button(intent:)` in the views.

### Verification

- `Scripts/verify.sh` must stay green on iOS and watchOS.
- iPhone 17 Pro simulator: start EMOM, press Cmd+L to lock. Check the Lock Screen presentation and the Dynamic Island compact, minimal and expanded views. Confirm the digits move while locked.
- Pause from the Lock Screen button, then reopen the app. The session must show `.paused`.
- CarPlay: Xcode simulator, I/O > External Displays > CarPlay. Check the `.small` layout. Buttons do nothing in CarPlay by design.
- Physical device: StandBy (charging, landscape). Paired Apple Watch Smart Stack mirror and paired Mac menu bar cannot be verified on a simulator. Report this honestly.
- After a boundary while suspended, confirm `isStale` shows the fallback text.

## Research

### Platform availability

- ActivityKit: iOS 16.1+, iPadOS 17+. Interactive buttons and `LiveActivityIntent`: iOS 17+. Smart Stack mirror: iOS 18 / watchOS 11+. CarPlay and macOS Tahoe mirror: iOS 26+. Not available on watchOS directly.
- `ActivityFamily.small` is the watchOS Smart Stack and CarPlay family; `.medium` is iOS and macOS.
- iOS 26: WWDC25 "What's new in widgets" names only `.supplementalActivityFamilies([.small])` for CarPlay and no Live Activity rendering API change for Liquid Glass. The system draws the glass background. `activityBackgroundTint(_:)` still applies. Unknown; check the Live Activities HIG page for current visual specs (WebFetch returned only its title).

### Entitlements, capabilities and Info.plist keys

- `NSSupportsLiveActivities = true` on the app target.
- No entitlement for Live Activities. App Group entitlement only if shared state is added.
- Widget extension needs its own bundle identifier and provisioning in Xcode Cloud.

### App Review and policy notes

- Guideline 2.5.16: widgets, extensions and notifications must relate to the app's content. A workout timer qualifies.
- HIG: keep the Live Activity to the current task and end it when the workout ends. Always end the activity on `reset` and on `.completed` with a final content state.
- The Live Activity must not imply phone/watch synchronization. The watch session is independent. The Smart Stack view is a mirror of the iPhone session; tapping it should open the iPhone app ("Launching your app from a Live Activity" chooses the target).

### Comparable implementations

- Apple "Emoji Rangers" sample: `ActivityAttributes`, Dynamic Island regions, `staleDate`, `update(_:alertConfiguration:)`, `end(_:dismissalPolicy:)`. https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities
- GymTimerPro (Swift, iOS 18.4): rest timer with a widget extension, shared attributes file, `LiveActivityManager`, UserDefaults persistence and a local-notification fallback. https://github.com/AlejandroEsteveMaza/GymTimerPro
- angelf4/pomodoro-timer (Swift, iOS 17): work/break Live Activity with compact and expanded Dynamic Island. https://github.com/angelf4/pomodoro-timer
- Interval Workout & HIIT Timer (Massive Interface LLC): shipping app with Live Activities, Dynamic Island and background notifications. https://apps.apple.com/app/id6757612687

### Open questions

- Persist the session so intents work after a relaunch? This conflicts with "sessions are in memory only".
- Which countdown is primary in the compact view: time to boundary or workout remaining? The boundary countdown goes stale first.

### Sources

- [Displaying live data with Live Activities](https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities) (Apple)
- [ActivityFamily](https://developer.apple.com/documentation/widgetkit/activityfamily) (Apple)
- [NSSupportsLiveActivities](https://developer.apple.com/documentation/bundleresources/information-property-list/nssupportsliveactivities) (Apple)
- [Text.init(timerInterval:pauseTime:countsDown:showsHours:)](https://developer.apple.com/documentation/swiftui/text/init(timerinterval:pausetime:countsdown:showshours:)) (Apple)
- [LiveActivityIntent](https://developer.apple.com/documentation/appintents/liveactivityintent) (Apple)
- [WWDC24 10068 Bring your Live Activity to Apple Watch, notes](https://wwdcnotes.com/documentation/wwdc24-10068-bring-your-live-activity-to-apple-watch/)
- [WWDC25 278 What's new in widgets, notes](https://wwdcnotes.com/documentation/wwdc25-278-whats-new-in-widgets/)
- [Using App Intents in Live Activity to pause a timer](https://developer.apple.com/forums/thread/783557) (Apple Developer Forums)
- [App Review Guidelines 2.5.16](https://developer.apple.com/app-store/review/guidelines/)
