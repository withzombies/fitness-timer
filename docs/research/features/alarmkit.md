# AlarmKit

AlarmKit (iOS 26) schedules system alarms and countdowns that alert at full volume through Silent mode and Focus, with a system Live Activity for the countdown. Recommendation: **Do** for Rest mode and for the final completion alert. **Experiment** before committing to one alarm per EMOM or Intervals boundary. This changes the "no background alerts" product constraint. Label it as a product decision.

## What

- `AlarmManager.shared.schedule(id:configuration:)` registers an alarm. The system owns the alert, the sound and the Lock Screen UI.
- `AlarmManager.AlarmConfiguration(countdownDuration:schedule:attributes:stopIntent:secondaryIntent:sound:)` describes it. `Alarm.CountdownDuration(preAlert:postAlert:)` gives a countdown in seconds. `Alarm.Schedule.fixed(Date)` gives an absolute date.
- `AlarmAttributes<Metadata>(presentation:metadata:tintColor:)` conforms to `ActivityAttributes`. `AlarmPresentation(alert:countdown:paused:)` holds `AlarmPresentation.Alert(title:stopButton:secondaryButton:secondaryButtonBehavior:)`, `AlarmPresentation.Countdown(title:pauseButton:)` and `AlarmPresentation.Paused(title:resumeButton:)`. `AlarmButton(text:textColor:systemImageName:)` styles each button.
- `AlarmManager.shared.pause(id:)`, `resume(id:)`, `cancel(id:)`, `stop(id:)` and `countdown(id:)` control the alarm. `alarmUpdates` is an `AsyncSequence` of `[Alarm]`.
- The widget extension renders `ActivityConfiguration(for: AlarmAttributes<FitTimerAlarmMetadata>.self)` and switches on `context.state.mode` (`.countdown`, `.paused`, `.alert`).
- Custom sound: `sound: .named("completion.wav")` (`AlertConfiguration.AlertSound`). The file must be in the main bundle or `Library/Sounds`.

## Why

- It is the only API that sounds while the phone is in Silent mode or a Focus. Local notifications (see `background-cues.md`) stay muted by the ringer switch.
- The system draws the countdown, the paused state and the full-screen alert. The app does not need to run.
- Rest mode is a single countdown that starts when the person taps Start Rest. That maps one-to-one onto a countdown alarm with pause and resume.
- The completion alert for EMOM, AMRAP and Intervals is one fixed date: start + 3 s + `WorkoutConfiguration.totalSeconds`.
- The system forwards the alert presentation to a paired Apple Watch.

## Why not

- iOS, iPadOS and Mac Catalyst 26 only. Not on watchOS. The watch app stays foreground-only.
- A countdown presentation requires a widget extension. Without it "the system may unexpectedly dismiss alarms and fail to alert". This depends on the target in `live-activities.md`.
- An alarm is a loud, full-screen event. One alarm per EMOM minute means a full-screen alert, a Stop button and a system sound every 60 s. That UX is untested. Apple positions AlarmKit for cooking timers and wake-up alarms, not for time-sensitive notifications.
- `pause(id:)` and `resume(id:)` work only in the countdown state. A fixed-date alarm cannot pause; the app must cancel and reschedule.
- Developers report that the stop intent is not called when a person swipes the alert away, and that alarms do not wake the app. Dense fan-out schedules were reported to fire late or not at all on locked devices.
- Double cue risk: when the app is in the foreground, `TimerSession` plays `.completion` through `AudioCuePlayer` and the alarm also fires. One must yield.

## How

### Changes to this repository

- `FitnessTimer.xcodeproj/project.pbxproj`, target `FitnessTimer`: add `NSAlarmKitUsageDescription` to the checked-in app Info.plist, for example "FIT TMR sounds the end of a rest or workout when the phone is locked or in Silent mode." Scheduling fails if the key is missing or empty.
- `FitnessTimer.xcodeproj/project.pbxproj`: the `FitnessTimerWidgets` target from `live-activities.md`. Add `FitnessTimer/LiveActivity/FitTimerAlarmMetadata.swift` (new, `nonisolated struct FitTimerAlarmMetadata: AlarmMetadata`) to the app and the extension. Keep it out of `FitnessTimerWatch`.
- `FitnessTimer/Timing/TimerDependencies.swift`: add `@MainActor protocol AlarmScheduling { func scheduleCountdown(id: UUID, seconds: Int, title: String) async throws; func scheduleAlert(id: UUID, at: Date, title: String) async throws; func pause(id: UUID) throws; func resume(id: UUID) throws; func cancel(id: UUID) throws }`. The watch injects a no-op.
- `FitnessTimer/Services/AlarmKitScheduler.swift` (new, iOS only): wraps `AlarmManager`, checks `authorizationState`, calls `requestAuthorization()` on first use, builds `AlarmAttributes` with `tintColor` from `TimerTheme`, passes `sound: .named("completion.wav")`.
- `FitnessTimer/Timing/TimerSession.swift`: on `start` schedule the completion alert for modes with `totalSeconds`; on `startRest` schedule a countdown of `restSeconds`; `pause`/`resume` forward to the Rest countdown or cancel and reschedule the fixed alert; `reset` and `.completed` cancel. Add a rule so `reconcile` skips `.completion` and the Rest `.transition` cue while an alarm covers that boundary, or cancel the alarm in `setForeground(true)` and reschedule in `setForeground(false)`. Choose one and test it.
- `FitnessTimerWidgets/WorkoutAlarmActivity.swift` (new): `ActivityConfiguration(for: AlarmAttributes<FitTimerAlarmMetadata>.self)`.
- `FitnessTimer/Services/WorkoutActivityIntents.swift` (new, proposed in `live-activities.md`): `StopAlarmIntent: LiveActivityIntent` passed as `stopIntent` so `TimerSession` learns the person stopped the alert.
- `FitnessTimerTests/TimerSessionTests.swift`: new cases with a `FakeAlarmScheduler`.

### Steps

1. RED: `TimerSessionTests`, Rest mode with a fake clock. `start(.defaults(for: .rest))` then `startRest()`. Assert the fake recorded `scheduleCountdown(seconds: 90)`. Then `pause()`; assert `pause(id:)` with the same id. `reset()`; assert `cancel(id:)`.
2. GREEN: add the protocol and the calls in `TimerSession`.
3. RED: EMOM 10 x 60 s. `start` must record `scheduleAlert(at: now + 603 s)`. Advance the fake clock to 603 s and assert the cue player did not receive `.completion` when the alarm scheduler is active, or that `cancel` was called on `setForeground(true)`. Pick the rule from the design decision above.
4. GREEN: implement the rule.
5. REFACTOR: share the boundary dates with the pure schedule function from `background-cues.md`.
6. Implement `AlarmKitScheduler` and the widget view. Keep `AlarmManager` calls off the 50 ms refresh path.
7. Experiment branch only: schedule one `Alarm.Schedule.fixed` alarm per boundary for a 5-round Intervals workout. Record how the full-screen alert behaves, whether Stop is required each time and whether later alarms fire late. Do not merge until the UX is reviewed.

### Verification

- `Scripts/verify.sh` green on iOS and watchOS.
- Simulator: the authorization prompt shows the usage string. Rest countdown shows in the Dynamic Island, pauses and resumes from the system UI. Completion alert fires with the phone locked (Cmd+L).
- Physical device only: Silent switch and Focus breakthrough, alert forwarding to Apple Watch, sound volume and looping behaviour of `completion.wav`, late or missed alarms after an hour locked. Report what was not tested.
- Foreground: confirm exactly one completion sound.

## Research

### Platform availability

- AlarmKit: iOS 26.0+, iPadOS 26.0+, Mac Catalyst 26.0+. No watchOS, tvOS or visionOS. The watch receives forwarded alerts only.
- Countdown and paused presentations are rendered as a Live Activity, so they need the widget extension and iOS 26.

### Entitlements, capabilities and Info.plist keys

- `NSAlarmKitUsageDescription` (required string).
- No separate entitlement is documented. Authorization is a runtime prompt; `AlarmManager.AuthorizationState` is `.notDetermined`, `.authorized` or `.denied`, and people can change it in Settings.
- `NSSupportsLiveActivities = true` for the countdown presentation.

### App Review and policy notes

- Apple frames AlarmKit as for "prominent alarms and countdowns", not as a replacement for critical alerts or time-sensitive notifications (WWDC25 230).
- Guideline 2.5.16: notifications and extensions must relate to the app. A rest-end and workout-end alarm relates directly.
- The alert overrides Silent mode and Focus. Make the setup screen say this before the first schedule. Respect `isSoundEnabled`: do not schedule alarms when sound is off, or make that a separate setting.

### Comparable implementations

- Apple sample "Scheduling an alarm with AlarmKit": one-time, repeating and countdown alarms, `stopIntent`, `secondaryIntent`, widget extension for the countdown. https://developer.apple.com/documentation/alarmkit/scheduling-an-alarm-with-alarmkit
- Prime Timer (Mischa Hildebrand, iOS 26): free timer app on AlarmKit with Live Activity progress and Control Center start. https://www.appgefahren.de/prime-timer-kostenlose-timer-app-mit-alarmkit-support-389607.html
- Fantastical: uses AlarmKit for prominent task and event alerts on iPhone and iPad. https://9to5mac.com/?p=1046020
- Create with Swift tutorial: authorization flow, `AlarmAttributes<EmptyMetadata>`, `.timer(duration:attributes:)`. https://www.createwithswift.com/scheduling-and-managing-alarms-in-swiftui-with-alarmkit/

### Open questions

- Does an alarm sound loop until Stop, or play `completion.wav` once? Unknown; check on device.
- Does the system still show the full-screen alert when FIT TMR is in the foreground? Unknown; check on device. This decides the double-cue rule.
- Is `stopIntent` called on swipe-dismiss in iOS 26.1+? Reports from June 2025 say no.
- Can the AlarmKit Live Activity and the custom workout Live Activity coexist in the Dynamic Island? Relevance scores apply only within one app's own activities.

### Sources

- [AlarmKit](https://developer.apple.com/documentation/alarmkit) (Apple)
- [AlarmManager](https://developer.apple.com/documentation/alarmkit/alarmmanager) (Apple)
- [AlarmPresentation](https://developer.apple.com/documentation/alarmkit/alarmpresentation) (Apple)
- [AlarmAttributes](https://developer.apple.com/documentation/alarmkit/alarmattributes) (Apple)
- [Alarm.CountdownDuration](https://developer.apple.com/documentation/alarmkit/alarm/countdownduration-swift.struct) (Apple)
- [AlarmConfiguration.init(countdownDuration:schedule:attributes:stopIntent:secondaryIntent:sound:)](https://developer.apple.com/documentation/alarmkit/alarmmanager/alarmconfiguration/init(countdownduration:schedule:attributes:stopintent:secondaryintent:sound:)) (Apple)
- [Scheduling an alarm with AlarmKit](https://developer.apple.com/documentation/alarmkit/scheduling-an-alarm-with-alarmkit) (Apple sample)
- [WWDC25 230 Wake up to the AlarmKit API, notes](https://wwdcnotes.com/documentation/wwdc25-230-wake-up-to-the-alarmkit-api/)
- [iOS 26 AlarmKit, developer reactions](https://mjtsai.com/blog/2025/06/20/ios-26-alarmkit/)
- [AlarmKit dense fan-out scheduling fires late](https://developer.apple.com/forums/thread/825427) (Apple Developer Forums)
