# AlarmKit

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Needs product decision | iPhone, iPad | Large | [Live Activities](live-activities.md) | Changes "foreground only" and "no background alerts" |

## Executive summary

When a rest ends or a workout finishes, the phone rings like the Clock app's timer, even when it is locked, face down and on Silent.

A lifter starts a 3-minute rest between heavy sets, locks the phone and puts it on the floor. The phone is on Silent. Today FIT TMR plays nothing once it leaves the screen. Even the planned [background cues](background-cues.md) stay muted by the Silent switch. The rest ends and nobody hears it. Lifters in Rest mode have this problem most. Every athlete who wants a loud end-of-workout signal also has it.

AlarmKit is Apple's system for app alarms and countdowns, new in iOS 26. We recommend it for two moments only: the end of each rest in Rest mode, and the end of an EMOM, AMRAP or Intervals workout. An alarm for every EMOM minute or every interval is not recommended until an experiment shows that it is usable, because each alarm takes over the screen and needs a tap to stop. It needs a product decision because FIT TMR now promises "foreground only" and "no background alerts". Effort is large: AlarmKit's countdown needs the same widget extension as [Live Activities](live-activities.md).

The largest risk is that the alarm is loud and takes over the whole screen. That is right for a rest that ends while the phone is face down, and wrong when the athlete is looking at the timer. The app must make sure the athlete never hears both the in-app tone and the alarm. Developers also report late alarms when many are booked close together on a locked phone.

## Design guidance

- **Where it appears.** A switch on the setup screen, next to the sound and haptics buttons, or in the same row on narrow phones: "Alarm when locked". It is off by default. Turning it on the first time shows a one-sentence explanation, then the system permission prompt.
- **Before start.** If the switch is on and permission is denied, the switch shows off, with the line "Alarms are off. Allow them in Settings." The line opens the app's page in the Settings app. This follows Apple's rule that the app must make clear when an alarm will not be scheduled.
- **Rest mode, running.** When the athlete taps "Start Rest", the system shows a countdown on the Lock Screen, in the Dynamic Island and in StandBy. Title: "Rest". It has a pause button. When rest ends, the full-screen alarm shows "Next set" and a "Stop" button, and plays FIT TMR's completion sound.
- **EMOM, AMRAP and Intervals, running.** One alarm only, at the end of the workout. Title: "Complete", with "Stop".
- **Paused.** The system countdown shows "Paused" with "Resume". Pausing in FIT TMR pauses the system countdown in Rest mode. For the workout-end alarm, pausing cancels it and resuming books it again.
- **Finished or reset.** Reset cancels every alarm. When the athlete stops the alarm, FIT TMR shows its normal finished or next-set state when opened.
- **App in front.** The athlete must hear one sound, not two. Either the app cancels its alarm while it is in front and books it again when it leaves, or the app stays quiet when an alarm covers that moment. Decide on a device (see Open questions).
- **Sound off.** When the sound button is off, book no alarm. An alarm that sounds through Silent mode after the athlete muted the app breaks trust.
- **Copy.** Short, in the athlete's words. Reuse catalog keys "Rest", "Complete", "Paused" and "Resume". New strings below are drafts; a reviewer must approve each translation before it goes into `Localizable.xcstrings`. The permission text (`NSAlarmKitUsageDescription`) also needs translations; how this project localizes Info.plist keys is an open question.

  | Language | Alarm when locked | Next set | Stop | Alarms are off. Allow them in Settings. |
  | --- | --- | --- | --- | --- |
  | English | Alarm when locked | Next set | Stop | Alarms are off. Allow them in Settings. |
  | Spanish | Alarma con bloqueo | Siguiente serie | Detener | Las alarmas están desactivadas. Actívalas en Ajustes. |
  | German | Alarm bei Sperre | Nächster Satz | Stopp | Alarme sind aus. Erlaube sie in den Einstellungen. |
  | French | Alarme écran verrouillé | Série suivante | Arrêter | Les alarmes sont désactivées. Autorisez-les dans Réglages. |
  | Italian | Allarme a schermo bloccato | Prossima serie | Ferma | Gli allarmi sono disattivati. Consentili in Impostazioni. |
  | Brazilian Portuguese | Alarme com tela bloqueada | Próxima série | Parar | Os alarmes estão desativados. Permita-os em Ajustes. |
  | Russian | Будильник при блокировке | Следующий подход | Стоп | Будильники выключены. Разрешите их в Настройках. |
  | Japanese | ロック中のアラーム | 次のセット | 停止 | アラームはオフです。設定で許可してください。 |
  | Korean | 잠금 중 알람 | 다음 세트 | 중단 | 알람이 꺼져 있습니다. 설정에서 허용하세요. |
  | Simplified Chinese | 锁屏时闹钟提醒 | 下一组 | 停止 | 闹钟已关闭。请在“设置”中允许。 |
  | Traditional Chinese | 鎖定時鬧鐘提醒 | 下一組 | 停止 | 鬧鐘已關閉。請在「設定」中允許。 |

- **Visual language.** The system draws the alarm. FIT TMR controls the tint and the countdown view in the widget extension. Use blue (`#4DA3FF`) as the tint for the rest countdown and orange (`#FF6B1A`) for a workout-end alarm. In the countdown view, use chalk (`#F4F2EE`) Barlow Condensed digits on near-black (`#0B0B0C`), like the in-app clock. The setup switch uses the existing 56 pt cue-button size.
- **Accessibility.** The switch has a label ("Alarm when locked") and a value ("On"/"Off", existing keys), like the haptics button. Do not show the state with colour only. The countdown view supports Dynamic Type sizes that Live Activities allow. The system alert handles VoiceOver for Stop.
- **iPhone, iPad, Apple Watch.** iPhone and iPad (iPadOS 26) are the same. Apple Watch has no AlarmKit API. The system shows the alert on a paired watch when the alarm fires; the FIT TMR watch app does nothing and stays foreground only. Do not imply that the watch app takes part.
- **What not to do.** Do not book an alarm for every countdown second or every EMOM minute in the first release. Do not turn the switch on by default. Do not book alarms when sound is off. Do not use AlarmKit as a replacement for notifications; Apple says it is not one.
- **Apple guidance.** [Human Interface Guidelines: Live Activities](https://developer.apple.com/design/human-interface-guidelines/live-activities) for the countdown, and [Notifications](https://developer.apple.com/design/human-interface-guidelines/notifications) for when an alert is right. The rules for alarm copy and the denied state come from WWDC25 session 230.

## Background

### What this feature enables

- **Heavy squat day.** A lifter uses Rest mode with 3-minute rests. After each set the lifter taps Start Rest, locks the phone and sits down. The phone is on Silent. At the end of rest the phone rings and shows "Next set".
- **Garage-gym AMRAP.** An athlete starts a 20-minute AMRAP, puts the phone face down on a bench, and plays music on a speaker. At 20 minutes the alarm sounds at full volume with "Complete".
- **Phone in a bag.** In a shared gym, an athlete runs Intervals with the phone in a gym bag on Silent. The workout-end alarm still sounds and shows on the paired Apple Watch.

**The Apple technology in plain words.** AlarmKit (iOS 26) lets an app book the same kind of alarm and countdown that the Clock app uses. The app asks for permission once; the prompt shows the app's own one-sentence reason. Then the app books an alarm: a countdown of N seconds, or a fixed time. The system owns everything after that. It shows the countdown on the Lock Screen, in the Dynamic Island and in StandBy, with pause and resume buttons. At the end it plays the alarm sound through Silent mode and Focus, with a full-screen alert and a Stop button. The app does not need to run. The countdown view needs a widget extension (a Live Activity). When a paired Apple Watch is near, the alert also shows on the watch. There is no watchOS API.

### How other apps do it

- **Apple's WWDC25 cooking timer demo (session 230).** Apple shows a countdown alarm with a custom alert title ("Food Ready!"), a Stop button and a secondary button with a custom action. Apple says the app must give "a short and descriptive explanation" of how it uses alarms, and "If denied, it's important to make it clear in your app's interface that the alarm will not be scheduled." *Copy:* the short permission text and the denied-state line. *Note:* Apple says alarms "are not a replacement for other prominent notifications".
- **Rouse: Alarms, Routines, Timers (Colby Clark).** Built on AlarmKit. The listing says its alarms "fire through Silent Mode" with "No notification workarounds". It offers HIIT routines with "Second-precision steps for Tabata, EMOM, and interval circuits", voice coaching and a Live Activity for routine progress. The listing does not say whether each routine step is an AlarmKit alarm. *Copy:* sell the Silent-mode benefit plainly. *Unknown:* how it avoids an alert for every step; do not assume.
- **Prime Timer (Mischa Hildebrand).** A free iPhone and iPad timer on AlarmKit (iOS 26). An appgefahren review describes a minimalist interface, Home Screen widgets, a Live Activity with a progress bar on the Lock Screen, and start from Control Center or the Action button. *Copy:* a single, clear countdown per timer.
- **Rest Timer – WaitWaitGo! (Srdan Stanic).** A gym rest timer. Its listing does not mention AlarmKit. Its FAQ says alerts need notification permission and that "the silent switch on the phone" must be off. *Lesson:* this is the exact gap AlarmKit fills for Rest mode.

**Lessons for FIT TMR**

- Use AlarmKit where one loud alarm is right: end of rest and end of workout.
- Write a short permission reason and show a clear denied state.
- Keep the countdown title to one word ("Rest") and the alert title to two ("Next set").
- Do not claim more than the public sources show about per-step alarms.

### Why we would do it

- It is the only public API that sounds while the phone is in Silent mode or a Focus. Local notifications ([background cues](background-cues.md)) stay muted by the Silent switch.
- The system draws the countdown, the paused state and the full-screen alert. FIT TMR does not need to run.
- Rest mode is a single countdown that starts when the athlete taps Start Rest. That maps one-to-one onto a countdown alarm with pause and resume.
- The end of EMOM, AMRAP and Intervals is one fixed time: start + 3 s + the workout's total length.
- The system shows the alert on a paired Apple Watch.

### Why we might not

- It breaks "foreground only" and "no background alerts". The product owner must accept that.
- iOS, iPadOS and Mac Catalyst 26 only. Not on watchOS. The watch app stays foreground only.
- A countdown presentation needs a widget extension. Without it, "the system may unexpectedly dismiss alarms and fail to alert". This depends on the target planned in [Live Activities](live-activities.md).
- An alarm is loud and full-screen. One alarm per EMOM minute means a full-screen alert, a Stop tap and a system sound every 60 s. That experience is not tested. Apple positions AlarmKit for cooking timers and wake-up alarms.
- Pause and resume work only in the countdown state. A fixed-time alarm cannot pause; the app must cancel and book again.
- Developers report that the stop action is not called when a person swipes the alert away, and that alarms do not wake the app. Dense schedules were reported to fire late or not at all on locked devices.
- Double-sound risk: with the app in front, FIT TMR plays its completion tone and the alarm also fires. One must yield.

### How it fits FIT TMR today

- Rest mode: `TimerSession.startRest()` in `FitnessTimer/Timing/TimerSession.swift` sets `restStartedAt` and starts one timed recovery with a known length (`WorkoutConfiguration.restSeconds`). That maps onto one countdown alarm.
- `WorkoutConfiguration.totalSeconds` (`FitnessTimer/Domain/WorkoutConfiguration.swift`) gives the length of EMOM, AMRAP and Intervals; it is `nil` for Rest mode.
- `completion.wav` is in `FitnessTimer/Resources/Sounds`.
- The app Info.plist is checked in at `Configuration/FitnessTimer-Info.plist`.
- There is no widget extension, no `FitnessTimer/LiveActivity/` folder and no AlarmKit code.

## Technical plan

### Changes to this repository

- `Configuration/FitnessTimer-Info.plist`: add `NSAlarmKitUsageDescription`, for example "FIT TMR sounds the end of a rest or workout when the phone is locked or in Silent mode." Scheduling fails if the key is missing or empty.
- `FitnessTimer.xcodeproj/project.pbxproj`: the `FitnessTimerWidgets` target (new) from [Live Activities](live-activities.md). Add `FitnessTimer/LiveActivity/FitTimerAlarmMetadata.swift` (new, `nonisolated struct FitTimerAlarmMetadata: AlarmMetadata`) to the app and the extension. Keep it out of `FitnessTimerWatch` with a synchronized-folder membership exception.
- `FitnessTimer/Timing/TimerDependencies.swift`: add `@MainActor protocol AlarmScheduling { func scheduleCountdown(id: UUID, seconds: Int, title: LocalizedStringResource) async throws; func scheduleAlert(id: UUID, at: Date, title: LocalizedStringResource) async throws; func pause(id: UUID) throws; func resume(id: UUID) throws; func cancel(id: UUID) throws }`. The watch injects a no-op.
- `FitnessTimer/Services/AlarmKitScheduler.swift` (new, iOS only): wraps `AlarmManager`, checks `authorizationState`, calls `requestAuthorization()` on first use, builds `AlarmAttributes` with `tintColor` from `TimerTheme`, passes `sound: .named("completion.wav")`.
- `FitnessTimer/Timing/TimerSession.swift`: on `start`, book the completion alert for modes with `totalSeconds`; on `startRest`, book a countdown of `restSeconds`; `pause`/`resume` forward to the Rest countdown or cancel and book the fixed alert again; `reset` and `.completed` cancel. Add one double-sound rule: either `reconcile` skips `.completion` and the Rest `.transition` cue while an alarm covers that boundary, or `setForeground(true)` cancels the alarm and `setForeground(false)` books it again. Choose one and test it.
- `FitnessTimer/Features/TimerTheme.swift` (`CueButtons`) and `FitnessTimer/Features/WorkoutSetupView.swift`: the "Alarm when locked" switch and denied line. Store the setting through `WorkoutStore` (see [stored settings](stored-settings.md)).
- `FitnessTimerWidgets/WorkoutAlarmActivity.swift` (new): `ActivityConfiguration(for: AlarmAttributes<FitTimerAlarmMetadata>.self)`, switching on `context.state.mode` (`.countdown`, `.paused`, `.alert`).
- `FitnessTimer/Services/WorkoutActivityIntents.swift` (new, proposed in [Live Activities](live-activities.md)): `StopAlarmIntent: LiveActivityIntent` passed as `stopIntent` so `TimerSession` learns the athlete stopped the alert.
- `FitnessTimerTests/TimerSessionTests.swift`: new cases with a `FakeAlarmScheduler` next to the fakes in `FitnessTimerTests/SessionFixture.swift`.

API notes:

- `AlarmManager.shared.schedule(id:configuration:)` registers an alarm.
- `AlarmManager.AlarmConfiguration(countdownDuration:schedule:attributes:stopIntent:secondaryIntent:sound:)` describes it. `Alarm.CountdownDuration(preAlert:postAlert:)` gives a countdown in seconds. `Alarm.Schedule.fixed(Date)` gives an absolute date.
- `AlarmAttributes<Metadata>(presentation:metadata:tintColor:)` conforms to `ActivityAttributes`. `AlarmPresentation(alert:countdown:paused:)` holds `AlarmPresentation.Alert(title:stopButton:secondaryButton:secondaryButtonBehavior:)`, `AlarmPresentation.Countdown(title:pauseButton:)` and `AlarmPresentation.Paused(title:resumeButton:)`. `AlarmButton(text:textColor:systemImageName:)` styles each button.
- `AlarmManager.shared.pause(id:)`, `resume(id:)`, `cancel(id:)`, `stop(id:)` and `countdown(id:)` control the alarm. `alarmUpdates` is an `AsyncSequence` of `[Alarm]`.
- Custom sound: `AlertConfiguration.AlertSound.named("completion.wav")`. The file must be in the main bundle or `Library/Sounds`.

### Steps

1. RED: `TimerSessionTests`, Rest mode with the fake clock. `start(.defaults(for: .rest))`, then `startRest()`. Assert the fake recorded `scheduleCountdown(seconds: 90)`. Then `pause()`; assert `pause(id:)` with the same id. `reset()`; assert `cancel(id:)`. Run and confirm the failure.
2. GREEN: add the protocol and the calls in `TimerSession`.
3. RED: EMOM 10 × 60 s. `start` must record `scheduleAlert(at: now + 603 s)`. Advance the fake clock to 603 s and assert the cue player did not receive `.completion` while the alarm scheduler is active, or that `cancel` was called on `setForeground(true)`, depending on the chosen rule.
4. GREEN: implement the rule.
5. RED/GREEN: `isSoundEnabled = false` books nothing; turning the setting off cancels booked alarms.
6. REFACTOR: share boundary times with the pure `CueSchedule` from [background cues](background-cues.md) if it exists by then.
7. Implement `AlarmKitScheduler` and the widget view. Keep `AlarmManager` calls off the 50 ms refresh path.
8. Experiment branch only: book one `Alarm.Schedule.fixed` alarm per boundary for a 5-round Intervals workout. Record how the full-screen alert behaves, whether Stop is needed each time and whether later alarms fire late. Do not merge until the experience is reviewed.

### Verification

- Run the fast local checks and the targeted tests; the full `Scripts/verify.sh` gate runs on iOS and watchOS.
- Simulator: the permission prompt shows the usage string. The Rest countdown shows in the Dynamic Island and pauses and resumes from the system UI. The completion alert fires with the phone locked (Cmd+L).
- Physical device only: Silent switch and Focus breakthrough, alert on a paired Apple Watch, volume and looping of `completion.wav`, late or missed alarms after an hour locked. Report what was not tested.
- With the app in front: confirm exactly one completion sound.

## Research

### Platform availability

- AlarmKit: iOS 26.0+, iPadOS 26.0+, Mac Catalyst 26.0+. No watchOS, tvOS or visionOS. Apple says alarms show "right on Apple Watch, if it's paired to iPhone when the alarm fires".
- Countdown and paused presentations are a Live Activity, so they need the widget extension. Apple: "If your alarm supports countdown functionality, your app is required to implement it using a Live Activity." The system still shows its own countdown when the Live Activity cannot show, for example after a restart before first unlock.

### Entitlements, capabilities and Info.plist keys

- `NSAlarmKitUsageDescription` (required string).
- No separate entitlement is documented. Authorization is a runtime prompt; `AlarmManager.AuthorizationState` is `.notDetermined`, `.authorized` or `.denied`, and people can change it in Settings.
- `NSSupportsLiveActivities = true` for the countdown presentation.

### App Review and policy notes

- Apple frames AlarmKit for "countdowns with a specific interval, like a cooking timer, or recurring alerts with a schedule, like a wake-up alarm", and not as a replacement for critical alerts or time-sensitive notifications (WWDC25 230).
- Guideline 2.5.16: notifications and extensions must relate to the app. A rest-end and workout-end alarm relates directly.
- The alert overrides Silent mode and Focus. The setup screen must say this before the first alarm. Respect the sound setting.

### Open questions

- Does an alarm loop `completion.wav` until Stop, or play it once? Unknown; check on a device.
- Does the system still show the full-screen alert when FIT TMR is in front? Unknown; check on a device. This decides the double-sound rule.
- Is `stopIntent` called on swipe-dismiss in iOS 26.1 and later? Reports from June 2025 say no.
- Can the AlarmKit Live Activity and the planned workout Live Activity both show? Relevance scores apply only within one app's own activities.
- How does this project localize Info.plist strings such as `NSAlarmKitUsageDescription`? No `InfoPlist.xcstrings` exists today.

### Sources

- [AlarmKit](https://developer.apple.com/documentation/alarmkit) (Apple)
- [AlarmManager](https://developer.apple.com/documentation/alarmkit/alarmmanager) (Apple)
- [AlarmPresentation](https://developer.apple.com/documentation/alarmkit/alarmpresentation) (Apple)
- [AlarmAttributes](https://developer.apple.com/documentation/alarmkit/alarmattributes) (Apple)
- [Alarm.CountdownDuration](https://developer.apple.com/documentation/alarmkit/alarm/countdownduration-swift.struct) (Apple)
- [AlarmConfiguration.init(countdownDuration:schedule:attributes:stopIntent:secondaryIntent:sound:)](https://developer.apple.com/documentation/alarmkit/alarmmanager/alarmconfiguration/init(countdownduration:schedule:attributes:stopintent:secondaryintent:sound:)) (Apple)
- [Scheduling an alarm with AlarmKit](https://developer.apple.com/documentation/alarmkit/scheduling-an-alarm-with-alarmkit) (Apple sample)
- [WWDC25 230 Wake up to the AlarmKit API](https://developer.apple.com/videos/play/wwdc2025/230) (Apple, session page and transcript)
- [WWDC25 230 Wake up to the AlarmKit API, notes](https://wwdcnotes.com/documentation/wwdc25-230-wake-up-to-the-alarmkit-api/)
- [iOS 26 AlarmKit, developer reactions](https://mjtsai.com/blog/2025/06/20/ios-26-alarmkit/)
- [AlarmKit dense fan-out scheduling fires late](https://developer.apple.com/forums/thread/825427) (Apple Developer Forums)
- [Rouse: Alarms, Routines, Timers](https://apps.apple.com/app/id6759535632) (App Store)
- [Prime Timer: free timer app with AlarmKit support](https://www.appgefahren.de/prime-timer-kostenlose-timer-app-mit-alarmkit-support-389607.html) (appgefahren)
- [Rest Timer – WaitWaitGo!](https://apps.apple.com/al/app/waitwaitgo/id1162311487) (App Store)
