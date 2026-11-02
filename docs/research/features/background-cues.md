# Background cues

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Set aside: cues play while locked during the HealthKit workout session that keeps a running workout going (see [Live Activities](live-activities.md)) | Not needed now | iPhone, iPad | Medium | None | Changes "foreground only" and "no background alerts" |

## Executive summary

Lock the phone in the middle of a workout and still hear "3, 2, 1" before each round, and the end tone when the workout is done.

Today FIT TMR is silent as soon as the athlete locks the phone or opens another app, for example to change a song. The clock stays correct, but every beep until the athlete comes back is lost. This hurts athletes who lock the phone to save battery or to stop sweaty accidental taps, and athletes who control music from another app. EMOM and Intervals have the most boundaries, so they lose the most cues.

We recommend this feature, but it needs a product decision because FIT TMR now promises "foreground only" and "no background alerts". The recommended way is the system's own scheduled notifications with FIT TMR's sounds. When the athlete leaves the app, FIT TMR hands the system a list of the coming cue times. When the athlete comes back, pauses or resets, FIT TMR takes the list back. The app does not run in the background. Effort is about one week on iPhone and iPad. Apple Watch stays foreground only.

The largest limits come from the system, not from us. The Ring/Silent switch mutes these sounds; only [AlarmKit](alarmkit.md) sounds through Silent mode. The athlete must allow notifications once. Delivery is not exact to the fraction of a second, and the system keeps at most 64 waiting notifications per app, so a long EMOM is covered in parts. The design must say all of this in plain words so nobody trusts a cue that will not come.

## Design guidance

- **Where it appears.** No new screen. On the setup screen, show a one-time card above START the first time an athlete starts a workout: "Hear cues when locked" with an "Allow notifications" button and a "Not now" text button. The system permission prompt opens only after "Allow notifications". Never show the system prompt at app launch.
- **Before start.** If permission is not decided, show the card once. If it was denied, show a small chalk-on-surface line under the cue buttons: "Locked-screen cues off. Allow notifications in Settings." The line opens the app's page in the Settings app. Do not show it again after the athlete dismisses it, until the next app version.
- **Running, app in front.** Nothing changes. The in-app beeps play as today. No notification banner may appear on top of the running timer.
- **Running, phone locked or another app in front.** At each boundary the athlete hears one combined sound: three beeps and the start tone. The Lock Screen shows a short notification: the next phase name ("Rest", "Work" or "Round 3"). At the end the athlete hears the completion tone and sees "Complete".
- **Paused.** Nothing sounds. Pausing in the app removes every waiting cue.
- **Finished or reset.** Nothing waits. The athlete returns to setup.
- **Sound off.** When the sound button is off, schedule nothing. The muted state ("Sound muted") already tells the athlete.
- **Silent mode.** Add the line "Silent mode mutes these cues." to the first-time card. Do not repeat it on every start.
- **Rest mode.** The work part counts up with no known end, so no cue can wait for it. After "Start Rest", one cue for the end of rest waits. Say nothing extra in the UI; behaviour matches what the athlete sees.
- **Copy.** Short, verb first. Reuse the phase names already in the String Catalog. New strings below are drafts; a reviewer must approve each translation before it goes into `Localizable.xcstrings`.

  | Language | Hear cues when locked | Allow notifications | Locked-screen cues off. Allow notifications in Settings. | Silent mode mutes these cues. |
  | --- | --- | --- | --- | --- |
  | English | Hear cues when locked | Allow notifications | Locked-screen cues off. Allow notifications in Settings. | Silent mode mutes these cues. |
  | Spanish | Oye los avisos con el móvil bloqueado | Permitir notificaciones | Avisos con bloqueo desactivados. Permite las notificaciones en Ajustes. | El modo silencio silencia estos avisos. |
  | German | Signale auch bei gesperrtem iPhone | Mitteilungen erlauben | Signale bei Sperre aus. Erlaube Mitteilungen in den Einstellungen. | Der Stummmodus schaltet diese Signale stumm. |
  | French | Signaux même iPhone verrouillé | Autoriser les notifications | Signaux verrouillé désactivés. Autorisez les notifications dans Réglages. | Le mode silencieux coupe ces signaux. |
  | Italian | Segnali anche a iPhone bloccato | Consenti notifiche | Segnali a schermo bloccato disattivati. Consenti le notifiche in Impostazioni. | La modalità silenziosa disattiva questi segnali. |
  | Brazilian Portuguese | Ouça os sinais com a tela bloqueada | Permitir notificações | Sinais com tela bloqueada desativados. Permita notificações em Ajustes. | O modo silencioso desativa estes sinais. |
  | Russian | Сигналы на заблокированном экране | Разрешить уведомления | Сигналы при блокировке выключены. Разрешите уведомления в Настройках. | Бесшумный режим отключает эти сигналы. |
  | Japanese | ロック中も合図を鳴らす | 通知を許可 | ロック中の合図はオフです。設定で通知を許可してください。 | 消音モードではこれらの合図は鳴りません。 |
  | Korean | 잠금 상태에서도 신호 듣기 | 알림 허용 | 잠금 중 신호가 꺼져 있습니다. 설정에서 알림을 허용하세요. | 무음 모드에서는 이 신호가 울리지 않습니다. |
  | Simplified Chinese | 锁屏时也播放提示音 | 允许通知 | 锁屏提示已关闭。请在“设置”中允许通知。 | 静音模式下这些提示音不会响。 |
  | Traditional Chinese | 鎖定時也播放提示音 | 允許通知 | 鎖定提示已關閉。請在「設定」中允許通知。 | 靜音模式下這些提示音不會響。 |

  Notification text reuses existing catalog keys: "Work", "Rest", "Round %lld" and "Complete".
- **Visual language.** The card uses the surface colour on the near-black background (`#0B0B0C`), chalk text (`#F4F2EE`) in Barlow, and the primary button style of START. Do not tint the card orange or blue; those colours mean work and rest. Buttons keep the 56 pt minimum of the existing cue buttons so a sweaty hand can hit them.
- **Accessibility.** The card is one VoiceOver group with a heading, then the two buttons. Text grows with Dynamic Type and wraps; buttons stay on screen in the narrow window tests. No animation is needed; if the card slides in, use a fade under Reduce Motion. The denied line is text, not only an icon.
- **iPhone, iPad, Apple Watch.** iPhone and iPad behave the same. On iPad the card stays at the width of the setup column. Apple Watch gets nothing: the watch app stays foreground only, and watchOS controls display sleep.
- **What not to do.** Do not promise "never miss a cue". Do not ask for permission at first launch. Do not show a banner for every countdown second. Do not use the Critical Alerts entitlement. Do not keep the app alive with silent audio (see [silent audio keep-alive](silent-audio-keep-alive.md)).
- **Apple guidance.** [Human Interface Guidelines: Notifications](https://developer.apple.com/design/human-interface-guidelines/notifications).

## Background

### What this feature enables

- **EMOM in a crowded box.** An athlete starts a 20-minute EMOM, locks the phone and puts it on the floor by the barbell. Each minute the phone plays the 3-2-1 and the start tone, so the athlete knows when to start the next set.
- **Music change mid-workout.** During Intervals 30/30, an athlete opens the music app to skip a song. The next rest starts on time with its sound, even though FIT TMR is not in front.
- **Battery saver.** An athlete on a long AMRAP locks the phone to save battery. At the end the completion tone sounds.

**The Apple technology in plain words.** A *local notification* is an alert that the app books on the device, with no server. The app gives the content (a title and a sound) and a *trigger* such as "in 63 seconds". The system delivers it at that time even when the app is suspended or closed; the app itself does not run. A custom sound is a short file in the app (under 30 seconds). The athlete must allow notifications once. The Ring/Silent switch mutes notification sounds. *Time Sensitive* is a delivery level that can break through Focus and the notification summary; the athlete can turn it off per app. An app may keep at most 64 waiting local notifications. A *background mode* such as `audio` keeps an app running, but App Review allows it only for real audio content, not to keep a timer alive.

### How other apps do it

- **Periodic Timer – Simple Repeat (Vladimir Kelin).** The App Store FAQ says "You should allow notifications" for background timing. It asks for permission when the person taps Start, not at launch. Settings has a link to the app's notification settings. The FAQ tells people to set Banner Style to Persistent to keep the alert on screen. It plays haptics in Silent mode. *Copy:* ask at Start, and link to Settings. *Avoid:* depending on people to change Banner Style.
- **Rest Timer – WaitWaitGo! (Srdan Stanic).** A gym rest timer. The listing says the app "won't work with the screen locked" unless notifications are allowed, and the FAQ says to make sure the silent switch is off. It shows remaining rest in the Dynamic Island and a Live Activity. *Copy:* say the limits plainly, including the silent switch. *Avoid:* hiding the silent-switch limit in an FAQ; FIT TMR shows it on the card.
- **SmartWOD Timer (SmartWOD GmbH).** A CrossFit timer that "Runs in the background". Version 1.47.0 notes say the For Time interval signal "now also sounds with the screen off or while you are in another app", so background sound was added late and per mode. Music is lowered when cues sound. *Copy:* treat background sound as a feature with its own tests per mode. *Avoid:* covering only some modes without saying so.
- **Interval Timer Pro (Beesoft Apps, copyright Deltaworks).** The listing says it runs in the "foreground, background or with device locked". Release notes fix "could not play alert when running in the background" (4.1.8) and alerts that "may not working in background" (4.1.1). *Lesson:* background alerts break after OS updates; FIT TMR needs device checks for each iOS release.
- **Seconds Pro (Runloop).** The listing says the timer "keeps running with the screen off" and keeps going while you use other apps. The listing does not say which iOS mechanism it uses, so we do not copy a technique from it. It also has a lock button so a stray tap does not pause a set. *Copy:* the promise to athletes, not an unknown method.
- **GymTimerPro (open source, Swift).** The README says a Live Activity shows the rest countdown on the Lock Screen and in the Dynamic Island. If that fails, the app books a local notification for the end of rest, which needs notification permission. *Copy:* the fallback idea; see [Live Activities](live-activities.md).

**Lessons for FIT TMR**

- Ask for notification permission at the first Start, with one sentence of reason, never at launch.
- Say the Silent-mode limit in the app, before the athlete depends on the cue.
- Cover every mode or say which mode is not covered (Rest work phase).
- Test background sound on a device after every iOS update.
- Do not copy claims whose mechanism is not public.

### Why we would do it

- Athletes lock phones and switch apps; today every cue in that time is silent.
- The system delivers local notifications while FIT TMR is suspended or closed. FIT TMR does not need background execution.
- App Review Guideline 2.5.4 lists "local notifications" as an intended background service.
- The timer engine is pure, so every future cue time is known when the athlete leaves the app.
- No account, no network, no new data. The privacy story does not change.

### Why we might not

- It breaks two promises in the README: "foreground only" and "no background alerts". The product owner must accept that.
- The Ring/Silent switch mutes notification sounds. In Silent mode the phone only vibrates. Only [AlarmKit](alarmkit.md) sounds through Silent mode.
- Delivery is not exact to the second. A 3-2-1 sent as three separate notifications can bunch up. One request per boundary with one combined sound file reduces this.
- Maximum 64 waiting requests per app. A 60-round EMOM needs more. Keep the soonest 64 and refill on the next return to the app.
- Sound files must be under 30 s, Linear PCM, IMA4, µLaw or aLaw in `aiff`, `wav` or `caf`.
- Rest mode's work phase has no end time. Nothing can wait for it until the athlete taps Start Rest.
- A denied permission means no background cues. The UI must say so.
- Time Sensitive needs a capability, and the athlete can turn it off per app.
- The `audio` background mode is not an alternative. Reviewers reject apps that use it "to keep the app alive" without real audio content. It becomes legitimate only if FIT TMR plays continuous audible content, such as narration; see [spoken cues](spoken-cues.md).

### How it fits FIT TMR today

- `FitnessTimer/App/FitnessTimerApp.swift` calls `session.setForeground(phase == .active)` on every `scenePhase` change. In `FitnessTimer/Timing/TimerSession.swift`, `setForeground(false)` calls `cancelUpdates()`, which cancels the update task and calls `cues.stop()`. No code runs until the app returns. On return the session reconciles elapsed time without cues.
- `TimerEngine.cue(from:to:)` (`FitnessTimer/Timing/TimerEngine.swift`) returns one `TimerCue` (`.countdown(Int)`, `.transition`, `.completion`) per boundary. The engine is pure, so all future cue times can be computed up front.
- Sound files are in `FitnessTimer/Resources/Sounds` (`beep.wav`, `transition.wav`, `completion.wav`). `SoundAsset` (`FitnessTimer/Domain/SoundAsset.swift`) maps cues to files. `AudioCuePlayer` (`FitnessTimer/Services/AudioCuePlayer.swift`) plays them in the foreground.
- The watch app (`FitnessTimerWatch/FitnessTimerWatchApp.swift`) reads the aggregate scene phase, as `FitnessTimerApp` does, and uses the same `setForeground` rule and stays foreground only.
- No notification code, no entitlements file and no `UIBackgroundModes` exist.

## Technical plan

### Changes to this repository

- `FitnessTimer/Timing/CueSchedule.swift` (new, pure, `nonisolated`, `Sendable`, shared with the watch target): `struct ScheduledCue: Equatable, Sendable { let offset: Duration; let cue: TimerCue }` and `enum CueSchedule { static func cues(for configuration: WorkoutConfiguration, restStartedAt: Duration?) -> [ScheduledCue]; static func upcoming(_ cues: [ScheduledCue], after elapsed: Duration, limit: Int) -> [ScheduledCue] }`.
- `FitnessTimer/Timing/TimerDependencies.swift`: add `@MainActor protocol CueScheduling { func requestAuthorization() async -> Bool; func schedule(_ cues: [ScheduledCue], from now: Duration) async; func cancelAll() async }`. The watch injects a no-op.
- `FitnessTimer/Services/LocalNotificationCueScheduler.swift` (new, iOS only): wraps `UNUserNotificationCenter.current()`. Groups cues by boundary. Builds `UNMutableNotificationContent` with `title`, `sound = UNNotificationSound(named: UNNotificationSoundName("boundary.wav"))` and `interruptionLevel = .timeSensitive`. Implements `UNUserNotificationCenterDelegate.userNotificationCenter(_:willPresent:)` and returns `[]` so a late request never plays over the in-app cue.
- `FitnessTimer/Resources/Sounds/boundary.wav` (new): `beep.wav` three times at 1 s spacing, then `transition.wav`, under 5 s. Reuse `completion.wav` for the end. Add the new case to `FitnessTimer/Domain/SoundAsset.swift` and `FitnessTimerTests/SoundAssetTests.swift`.
- `FitnessTimer/Timing/TimerSession.swift`: in `setForeground(false)` with `status == .running`, compute `CueSchedule.upcoming(...)` from `elapsed` and call `schedule`. In `setForeground(true)`, `pause()`, `reset()` and on `.completed`, call `cancelAll`. Skip scheduling when `isSoundEnabled == false`.
- `FitnessTimer/Features/WorkoutSetupView.swift`: the first-time card and the denied line from Design guidance. New strings go into `FitnessTimer/Resources/Localizable.xcstrings` with reviewed translations.
- `FitnessTimer.xcodeproj/project.pbxproj`, target `FitnessTimer`: `CODE_SIGN_ENTITLEMENTS = Configuration/FitnessTimer.entitlements` (new) with `com.apple.developer.usernotifications.time-sensitive: true`. Confirm the key name in the Xcode capability editor; the documentation page did not load.
- Tests: `FitnessTimerTests/CueScheduleTests.swift` (new) and new cases in `FitnessTimerTests/TimerSessionTests.swift` with a `FakeCueScheduler` next to the fakes in `FitnessTimerTests/SessionFixture.swift`.

Boundary schedule sketch for `CueSchedule`. All offsets are in the session's elapsed timeline. Preparation ends at 3 s.

```swift
static func boundaries(for c: WorkoutConfiguration, restStartedAt: Duration?) -> [(Duration, TimerCue)] {
    let lead = Duration.seconds(3)
    switch c.mode {
    case .amrap:
        return [(lead + .seconds(c.workSeconds), .completion)]
    case .emom:
        let ends = (1 ... c.rounds).map { lead + .seconds($0 * c.workSeconds) }
        return ends.dropLast().map { ($0, .transition) } + [(ends.last!, .completion)]
    case .intervals:
        let cycle = c.workSeconds + c.restSeconds
        var out: [(Duration, TimerCue)] = []
        for r in 0 ..< c.rounds {
            let workEnd = lead + .seconds(r * cycle + c.workSeconds)
            out.append((workEnd, r == c.rounds - 1 ? .completion : .transition))
            if r < c.rounds - 1 { out.append((lead + .seconds((r + 1) * cycle), .transition)) }
        }
        return out
    case .rest:
        guard let restStartedAt else { return [] }
        return [(restStartedAt + .seconds(c.restSeconds), .transition)]
    }
}
```

`cues(for:restStartedAt:)` expands each boundary into `.countdown(3)`, `.countdown(2)` and `.countdown(1)` at minus 3, 2 and 1 s, plus the boundary cue, and adds the preparation `.transition` at 3 s. `upcoming(_:after:limit:)` keeps `offset > elapsed`, sorts and truncates to `limit` (64 minus other waiting requests). The notification adapter merges each boundary's four cues into one request at `boundary - 3 s` with `boundary.wav`, and one request at the end with `completion.wav`.

### Steps

1. RED: `CueScheduleTests`. For Intervals 30/30 × 5, assert boundaries at 33, 63, 93 … and `.completion` at 273 s. For EMOM 60 × 10, assert 9 transitions and completion at 603 s. For Rest with `restStartedAt = 40 s` and 90 s rest, assert one transition at 130 s. For AMRAP 600 s, assert only completion at 603 s. Run and confirm the failure.
2. GREEN: implement `CueSchedule.boundaries` and `cues`.
3. RED: property-style test. Step `TimerEngine.snapshot(at:)` from 0 to total + 1 s and collect `cue(from:to:)`. Assert equality with `CueSchedule.cues`.
4. GREEN/REFACTOR: fix any off-by-one; keep both functions pure.
5. RED: `TimerSessionTests`. With a `FakeCueScheduler`, start EMOM, advance 10 s, call `setForeground(false)`. Assert `schedule` received only cues with `offset > 10 s`. `setForeground(true)` must call `cancelAll`. `pause()` while in the background must call `cancelAll`. `isSoundEnabled = false` must schedule nothing.
6. GREEN: wire `TimerSession`.
7. Implement `LocalNotificationCueScheduler`; add `boundary.wav`; check the format with `afinfo`.
8. Add the entitlement and `.timeSensitive`.
9. Add the setup card and denied line; add a `FitnessTimerUITests` check that START and the card buttons stay on screen in the narrow window and with accessibility text sizes.

### Verification

- Run the fast local checks (`swiftformat --lint .`, `swiftlint lint --strict`) and the targeted tests; the full `Scripts/verify.sh` gate runs on iOS and watchOS.
- iPhone simulator: start Intervals and press Cmd+L. Hear `boundary.wav` 3 s before each boundary and `completion.wav` at the end. Unlock and return before a boundary; the in-app cue plays once and no notification sounds. Pause in the app and lock; nothing fires.
- Check that waiting requests never exceed 64 for a 100-round EMOM.
- The simulator cannot test the Ring/Silent switch, Focus breakthrough or delivery accuracy in Low Power Mode. Test these on a device and report them honestly.

## Research

### Platform availability

- `UNUserNotificationCenter`, `UNTimeIntervalNotificationTrigger`, `UNNotificationSound(named:)`: iOS 10+. `UNNotificationInterruptionLevel.timeSensitive`: iOS 15+. Also on watchOS, but out of scope for the foreground-only watch app.
- Compared with [Live Activities](live-activities.md): a Live Activity shows time but plays no sound. Compared with [AlarmKit](alarmkit.md): AlarmKit sounds through Silent mode but shows a full-screen alert per alarm. Local notifications are the quiet middle: audible when the ringer is on, no app execution, and they cover every boundary.

### Entitlements, capabilities and Info.plist keys

- Time Sensitive Notifications capability (entitlement `com.apple.developer.usernotifications.time-sensitive`; confirm in Xcode). No Apple approval, unlike Critical Alerts.
- No `UIBackgroundModes`. No Info.plist key for local notifications.
- Sound files in the main bundle; `FitnessTimer/Resources/Sounds` already ships there.

### App Review and policy notes

- Guideline 2.5.4: "Multitasking apps may only use background services for their intended purposes: VoIP, audio playback, location, task completion, local notifications, etc."
- Guideline 2.5.16: notifications must relate to the app's content.
- Time Sensitive is for notifications that need immediate attention. A phase change in a running workout qualifies. The person can turn it off per app.
- Documented 2.5.4 rejections: apps with the `audio` mode were rejected until reviewers could hear real content; reviewers wrote that the app "uses background audio to keep the app alive".

### Open questions

- One request per boundary (3-2-1 plus tone in one file) or four requests? Device tests decide.
- Ship with [Live Activities](live-activities.md) in one release, or ship notifications first?
- Does the product owner accept the change to "foreground only" and "no background alerts"? The README, privacy page and App Store text must change with it.
- How late do notifications arrive on a locked device in Low Power Mode? Not measured.

### Sources

- [App Review Guidelines, 2.5.4 and 2.5.16](https://developer.apple.com/app-store/review/guidelines/) (Apple)
- [Scheduling a notification locally from your app](https://developer.apple.com/documentation/usernotifications/scheduling-a-notification-locally-from-your-app) (Apple)
- [UNNotificationSound](https://developer.apple.com/documentation/usernotifications/unnotificationsound) (Apple)
- [UNNotificationInterruptionLevel.timeSensitive](https://developer.apple.com/documentation/usernotifications/unnotificationinterruptionlevel/timesensitive) (Apple)
- [Configuring background execution modes](https://developer.apple.com/documentation/xcode/configuring-background-execution-modes) (Apple)
- [Does UNNotificationRequest have a 64-notification limit?](https://developer.apple.com/forums/thread/811171) (Apple Developer Forums, accepted answer from an Apple engineer)
- [Repeatedly rejected for Guideline 2.5.4](https://developer.apple.com/forums/thread/826849) (Apple Developer Forums)
- [WWDC21 10091 Send communication and Time Sensitive notifications, notes](https://wwdcnotes.com/documentation/wwdc21-10091-send-communication-and-time-sensitive-notifications/)
- [Periodic Timer – Simple Repeat](https://apps.apple.com/us/app/id933241656) (App Store)
- [Rest Timer – WaitWaitGo!](https://apps.apple.com/al/app/waitwaitgo/id1162311487) (App Store)
- [SmartWOD Timer – WOD Clock](https://apps.apple.com/us/app/smartwod-timer-wod-clock/id1248966041) (App Store)
- [Interval Timer Pro](https://apps.apple.com/us/app/-/id395652793) (App Store)
- [Seconds Pro Interval Timer](https://apps.apple.com/us/app/seconds-pro-interval-timer-for-hiit-tabata/id363978811) (App Store)
- [GymTimerPro](https://github.com/AlejandroEsteveMaza/GymTimerPro) (GitHub README)
