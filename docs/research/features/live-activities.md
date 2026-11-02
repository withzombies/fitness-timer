# Live Activities and Dynamic Island

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Done 2026-11-02: display, background runtime through an HealthKit workout session that saves nothing, launch Health sheet; see [the plan](../../../plans/active/live-activities/plan.md) | Done | iPhone (also shown on iPad Lock Screen, Mac menu bar, Apple Watch Smart Stack, CarPlay) | Large | [App Intents](app-intents-siri.md), [Stored settings](stored-settings.md) (done) | Changes "foreground only" |

**What shipped differs from this research.** The app keeps running while the phone is locked, so the card changes phase and the cues play; it is not silent outside the app. The large clock is the workout's time remaining; the phase name has its own countdown, and the compact island shows the interval in orange or blue. There is no Pause/Resume button yet. The research below predates the device tests; [the plan](../../../plans/active/live-activities/plan.md) records the design and its evidence.

## Executive summary

An athlete can lock the phone or switch to the music app and still see the workout clock on the Lock Screen and in the Dynamic Island. The minutes and seconds keep moving while FIT TMR is not on screen.

Today FIT TMR is foreground only. When a person locks the phone or opens another app, the time disappears until they come back. In a gym people lock the phone to save the battery, change songs between rounds, or leave the phone face up on a bench and glance at it. Lifters, CrossFit athletes and coaches all have this problem.

The recommendation needs a product decision, because it changes the "foreground only" promise: the timer becomes visible outside the app. It stays silent outside the app; cues still need the app on screen (see [background cues](background-cues.md) and [AlarmKit](alarmkit.md)). If the product owner agrees, we recommend it. It is more than a week, because it adds the app's first extension. [Controls](controls.md), [widgets](widgets.md) and [AlarmKit](alarmkit.md) reuse that extension.

The largest risk is a display that goes out of date. FIT TMR has no server. While the app is suspended, the system can count the time down by itself, but it cannot change the words. "Work, round 3" cannot change to "Rest, round 3" until the person opens the app. The design must show the always-correct number (time left in the whole workout) first and mark the round label as out of date when it is. A second risk: Apple ends a Live Activity after eight hours.

## Design guidance

- **Where it appears.** It starts by itself when a workout starts in FIT TMR. It shows on the iPhone Lock Screen, in the Dynamic Island, in StandBy, on a paired Mac's menu bar, in the Apple Watch Smart Stack and on the CarPlay Dashboard. Add a setting in FIT TMR to turn it off ("Show on Lock Screen"), as Apple recommends. People can also turn it off per app in Settings.
- **What it shows, by priority.**
  1. The big countdown: time left in the whole workout (EMOM, AMRAP, Intervals). The system counts it down by itself, so it is always right.
  2. Mode and round: "EMOM · Round 3 / 10". Correct when shown; it goes out of date at the next boundary while the app is suspended.
  3. Phase colour and word: orange "Work" or blue "Rest". Same limit as the round.
  4. Rest mode: no total time exists. During recovery show the recovery countdown; during work show the work time counting up.
- **Presentations.**
  - *Lock Screen and StandBy:* mode, round, phase word, the big countdown in Barlow Condensed and one button. Height 84–160 pt, standard 14 pt margins. Background `#0B0B0C` with chalk `#F4F2EE` text. Check contrast on the Always-On display and in StandBy Night Mode (red tint).
  - *Dynamic Island, compact:* leading: a small orange or blue phase dot plus the round ("R3"); trailing: the countdown. Keep both sides narrow and snug against the camera.
  - *Dynamic Island, minimal:* the countdown only. Apple's own Timer shows the remaining time, not an icon.
  - *Limited width (landscape, narrow Dynamic Island):* fit in a 28 pt circle: the countdown in minutes only, or the phase dot.
  - *Expanded:* the Lock Screen layout, wrapped close to the camera.
  - *Apple Watch Smart Stack and CarPlay:* a small layout with the countdown and the round. No buttons in CarPlay; the system disables them.
- **States.**
  - *Before start:* none. A Live Activity exists only while a workout runs.
  - *Get ready:* "Get ready" and the 3-second lead-in.
  - *Running:* as above.
  - *Paused:* "Paused" and the frozen time. The button changes to Resume.
  - *Out of date:* after the next boundary while suspended, replace the round line with "Open FIT TMR to see the round". Keep the workout countdown.
  - *Finished:* "Complete" with the total time. End the Live Activity at once and remove it after a short time (Apple suggests 15 to 30 minutes; for a timer, a few minutes is enough).
  - *Reset:* end and remove at once.
  - *Turned off:* in Settings or in FIT TMR, nothing shows; the app works as today.
- **One button only.** Apple asks for at most one control. Use Pause / Resume. Do not add Add round or Reset: a mistap on the Lock Screen must not lose a workout.
- **Copy (String Catalog, all 11 languages).** Reuse existing entries:

  | Key | en | es | de | fr | it | pt-BR | ru | ja | ko | zh-Hans | zh-Hant |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | Work (exists) | Work | Trabajo | Belastung | Effort | Lavoro | Esforço | Нагрузка | 運動 | 운동 | 训练 | 訓練 |
  | Rest (exists) | Rest | Descanso | Erholung | Repos | Recupero | Descanso | Отдых | 休憩 | 휴식 | 休息 | 休息 |
  | Get ready (exists) | Get ready | Prepárate | Bereit machen | Préparez-vous | Preparati | Prepare-se | Приготовьтесь | 準備 | 준비 | 准备 | 準備 |
  | Paused (exists) | Paused | En pausa | Pausiert | En pause | In pausa | Pausado | Пауза | 一時停止中 | 일시 정지됨 | 已暂停 | 已暫停 |
  | Round %lld / %lld (exists) | Round 3 / 10 | Ronda 3 / 10 | Runde 3 / 10 | Tour 3 / 10 | Round 3 / 10 | Rodada 3 / 10 | Раунд 3 / 10 | ラウンド 3 / 10 | 라운드 3 / 10 | 第 3 / 10 轮 | 第 3 / 10 回合 |
  | Workout time (exists) | Workout time | Tiempo de entrenamiento | Workout-Dauer | Durée de la séance | Durata allenamento | Duração do treino | Время тренировки | ワークアウト時間 | 운동 시간 | 训练时长 | 訓練時長 |
  | Complete (exists) | Complete | Completado | Abgeschlossen | Terminé | Completato | Concluído | Завершено | 完了 | 완료 | 已完成 | 已完成 |
  | Pause / Resume (exist) | Pause / Resume | Pausar / Reanudar | Pause / Weiter | Pause / Reprendre | Pausa / Riprendi | Pausar / Retomar | Пауза / Продолжить | 一時停止 / 再開 | 일시 정지 / 재개 | 暂停 / 继续 | 暫停 / 繼續 |
  | Open FIT TMR to see the round (new, draft) | Open FIT TMR to see the round | Abre FIT TMR para ver la ronda | FIT TMR öffnen, um die Runde zu sehen | Ouvrez FIT TMR pour voir le tour | Apri FIT TMR per vedere il round | Abra o FIT TMR para ver a rodada | Откройте FIT TMR, чтобы увидеть раунд | ラウンドはFIT TMRで確認 | 라운드는 FIT TMR에서 확인 | 打开 FIT TMR 查看轮次 | 打開 FIT TMR 查看回合 |
  | Show on Lock Screen (new, draft) | Show on Lock Screen | Mostrar en la pantalla bloqueada | Auf dem Sperrbildschirm zeigen | Afficher sur l'écran verrouillé | Mostra su schermata di blocco | Mostrar na Tela Bloqueada | Показывать на заблокированном экране | ロック画面に表示 | 잠금 화면에 표시 | 在锁定屏幕上显示 | 在鎖定畫面上顯示 |

  New entries are drafts and need native review. Format all times with Foundation styles; Barlow Condensed needs ASCII digits.
- **FIT TMR visual language.** Lock Screen background `#0B0B0C`, chalk `#F4F2EE` text, orange `#FF6B1A` for work and blue `#4DA3FF` for rest, Barlow Condensed for the digits and Barlow for words. The Dynamic Island background is always black; use the orange and blue as bold accents and as the key line tint. No app icon in a container; a small wordmark at most. Animations: at most two seconds, none on the Always-On display.
- **Accessibility.** The phase must never be in colour only: always show the word "Work" or "Rest". VoiceOver reads the mode, the round, the phase and the time in words (the app already formats spoken durations). Medium weight or heavier text; check large Dynamic Type on the Lock Screen. Respect Reduce Motion: no pulsing digits.
- **iPhone, iPad and Apple Watch.** iPhone shows every presentation. iPad shows only the Lock Screen layout. On Apple Watch, the Smart Stack shows a copy of the iPhone workout. It is not the watch app's own workout. Apple says a tap on it opens the watch app if one exists; FIT TMR has one, so a tap would open the separate watch timer. That can confuse people (see Open questions).
- **What not to do.** Do not show a phase word that may be wrong without the out-of-date fallback. Do not use alerts or sounds; they suggest background cues that FIT TMR does not have. Do not add ads or tips. Do not draw attention to the Dynamic Island inside the app. Do not imply phone/watch synchronization.
- **Human Interface Guidelines:** [Live Activities](https://developer.apple.com/design/human-interface-guidelines/live-activities).

## Background

### What this feature enables

- **Music between rounds.** During a 20-minute AMRAP, an athlete switches to the music app to skip a song. The Dynamic Island still shows 12:41 left.
- **Locked phone on the bench.** A lifter locks the phone to save battery during a long EMOM. One glance at the Lock Screen shows the workout time left and the round.
- **Watch glance.** A runner with the phone in a pocket raises the wrist and sees the iPhone workout's countdown in the Smart Stack.

**The Apple technology in plain words.** A *Live Activity* is a live card that the system shows on the Lock Screen, in the *Dynamic Island* (the pill-shaped area at the top of newer iPhones), in StandBy, on a paired Mac or Apple Watch, and in CarPlay. The app starts it while on screen. The card's design lives in a *widget extension*, but it is not a widget: it has no timeline. Only the app (or a push message from a server) can change the card's content. The system can, however, draw a running clock by itself from a start and end time, so the digits keep moving while the app is suspended. A *stale date* tells the system when the content is out of date. Apple limits a Live Activity to eight hours of activity; after it ends it can stay on the Lock Screen for up to four more hours (12 hours in total). Buttons on the card run App Intents in the app. People can turn Live Activities off per app in Settings.

### How other apps do it

- **Apple Clock (Timer).** Starting a timer starts a Live Activity. Apple's guidance uses it as the model for the minimal presentation: it "displays the remaining time instead of a static icon" ([HIG: Live Activities](https://developer.apple.com/design/human-interface-guidelines/live-activities)). The Action button "Set Timer" action starts the Live Activity without opening Clock ([HIG: Action button](https://developer.apple.com/design/human-interface-guidelines/action-button)).
  - Copy: the countdown is the content, even in the smallest form.
- **Strava.** A Live Activity appears when recording starts and ends when the activity is saved. It shows elapsed time, distance and pace; a tap opens Strava. People cannot choose the stats. A "More Frequent Updates" setting costs more battery ([Strava support](https://support.strava.com/en-us/articles/15401559-strava-live-activities-on-ios)).
  - Works: automatic start and end tied to the workout; three numbers only.
  - Copy: start and end with the workout; a clear setting to turn it off.
- **StrongLifts.** During a workout the Lock Screen and Dynamic Island show the rest time and the next set; press and hold the Dynamic Island for the full card ([StrongLifts help](https://support.stronglifts.com/article/126-apple-live-activities-and-dynamic-island)).
  - Works: the rest countdown is exactly the gym question "how long until my next set?".
  - Copy: the Rest mode layout (recovery countdown first).
- **Flighty.** Live Activities show departure countdowns, gate changes and arrival progress and "continue updating in the background", even over in-flight messaging Wi-Fi ([Flighty help](https://flighty.com/help/live-activities-widgets)).
  - Works: frequent text changes, because a server sends updates.
  - Avoid: FIT TMR has no server, so we cannot change text in the background. Design for content that the system clock alone keeps correct.
- **Interval timer apps (Just Timers, Prime Timer).** Just Timers sorts Live Activities so the timer closest to expiring is on top and shipped "Significant fixes for Live Activities and notifications" ([App Store](https://apps.apple.com/us/app/just-timers/id1453573845)). Prime Timer shows "a Live Activity with a progress bar on your Lock Screen" and fixed a bug that made it "go blank and occupy the entire Dynamic Island" ([App Store](https://apps.apple.com/cd/app/prime-timer-just-one-button/id6753709271)).
  - Avoid: shipping without device checks of every presentation.
- **Interval Workout & HIIT Timer (Massive Interface LLC).** Advertises "full support for Live Activities on the Lock Screen and Dynamic Island" in its paid tier, and says the timer keeps running in the background and sends notifications while people use other apps ([App Store](https://apps.apple.com/app/id6757612687)).
  - Lesson: competitors pair the Live Activity with background alerts. FIT TMR would offer the display without sound unless [background cues](background-cues.md) also ship.
- **angelf4/pomodoro-timer (open source, iOS 17).** A work/break Live Activity with compact and expanded Dynamic Island layouts. The README says the Live Activity switches to break mode when the work interval ends ([GitHub](https://github.com/angelf4/pomodoro-timer)). How it updates while suspended is not stated.
  - Lesson: check any claim of automatic phase switching; without a server or background time, the app cannot change the card's text.
- **GymTimerPro (open source).** A rest timer with a widget extension, shared attributes, a Live Activity manager, state saved in UserDefaults and a local-notification fallback when Live Activities are unavailable ([GitHub](https://github.com/AlejandroEsteveMaza/GymTimerPro)).
  - Lesson: a simple, readable reference for the code layout. Its notification fallback is a background alert that FIT TMR does not allow today.

**Lessons for FIT TMR**

- Start and end the Live Activity with the workout. Offer an in-app off switch.
- Lead with the number the system can keep right by itself; mark text that may be out of date.
- One button at most (Pause/Resume).
- Rest mode: show the recovery countdown first, as StrongLifts does.
- Test each presentation on a device.

### Why we would do it

- People lock the phone or switch apps during a workout. The Live Activity keeps the time visible.
- The digits stay correct while the app is suspended, because the system draws the clock from start and end times.
- One Live Activity reaches the Lock Screen, Dynamic Island, StandBy, Mac, Apple Watch and CarPlay. No watch code is needed for the Smart Stack copy.
- [AlarmKit](alarmkit.md) countdowns need a widget extension with a Live Activity layout. This work is a prerequisite.

### Why we might not

- It changes the "foreground only" promise. The time shows outside the app, but cues do not play there. People may expect sound.
- The card cannot change its own words. Without a server, the round and phase label go out of date after the next boundary. The time-to-boundary countdown stops at 0:00; the workout-remaining countdown stays correct.
- No sound. Audible cues need [background cues](background-cues.md) or [AlarmKit](alarmkit.md).
- Buttons run in the app. If the system has ended the app, Pause from the Lock Screen relaunches it with no workout in memory. Keeping the session across a relaunch is a second product decision.
- Eight hours maximum. `WorkoutConfiguration` allows longer workouts.
- A new target and new signing in Xcode Cloud (`docs/xcode-cloud.md`).

### How it fits FIT TMR today

- `TimerEngine` (`FitnessTimer/Timing/TimerEngine.swift`) computes a `TimerSnapshot` for any elapsed time, including `remainingSeconds` (to the next boundary) and `workoutRemainingSeconds`. The first three seconds are the `.preparing` lead-in.
- `TimerSession` (`FitnessTimer/Timing/TimerSession.swift`) has `start`, `pause`, `resume`, `reset`, `addRound`, `removeRound`, `startRest` and `setForeground`. Its update loop waits 50 ms per step through `ContinuousTimerClock` in `FitnessTimer/Timing/TimerDependencies.swift`.
- `FitnessTimer/App/FitnessTimerApp.swift` calls `session.setForeground(phase == .active)` from the scene phase.
- Colours and fonts are in `FitnessTimer/Features/TimerTheme.swift`; the fonts are in `FitnessTimer/Resources/Fonts/` and listed under `UIAppFonts` in `Configuration/FitnessTimer-Info.plist`.
- No widget extension, no `NSSupportsLiveActivities` key and no App Intents.

## Technical plan

### Changes to this repository

- `FitnessTimer.xcodeproj/project.pbxproj`: add or reuse target `FitnessTimerWidgets` (new, iOS app extension, bundle ID `dev.aquilon.fitnesstimer.widgets`, checked-in `Configuration/FitnessTimerWidgets-Info.plist` (new) with `NSExtension.NSExtensionPointIdentifier` = `com.apple.widgetkit-extension` and `UIAppFonts`). Sources: `FitnessTimerWidgets/` (new), `FitnessTimer/LiveActivity/WorkoutActivityAttributes.swift` (new), `FitnessTimer/Features/TimerTheme.swift` and the fonts in `FitnessTimer/Resources/Fonts/`. Embed the extension in `FitnessTimer` and add it to the shared scheme build action. [Controls](controls.md) and [widgets](widgets.md) share this target.
- `Configuration/FitnessTimer-Info.plist`: add `NSSupportsLiveActivities = true`. `LM_SKIP_METADATA_EXTRACTION` must already be gone (see [App Intents](app-intents-siri.md)).
- App Group: not required for a plain Live Activity, because the content state carries all data. Keep it out of the first slice.
- `FitnessTimer/LiveActivity/WorkoutActivityAttributes.swift` (new): `struct WorkoutActivityAttributes: ActivityAttributes` with a `ContentState` of `phase: TimerPhase`, `round`, `totalRounds`, `phaseStart: Date`, `phaseEnd: Date?`, `workoutEnd: Date?`, `pausedAt: Date?`, `countedRounds`. Keep it under 4 KB. Add `LiveActivity/` files to the watch membership exceptions in `FitnessTimer.xcodeproj/project.pbxproj`; ActivityKit is not on watchOS.
- `FitnessTimer/Timing/WorkoutActivityState.swift` (new): a pure, `nonisolated`, `Sendable` struct built from a `TimerSnapshot`, the configuration, the status and `now`. It builds on the watch too.
- `FitnessTimer/Timing/TimerDependencies.swift`: add `@MainActor protocol WorkoutActivityControlling { func start(_ state: WorkoutActivityState); func update(_ state: WorkoutActivityState); func end() }`. The watch and previews inject a no-op.
- `FitnessTimer/Services/LiveActivityController.swift` (new, iOS only, add to the watch membership exceptions): adapts the protocol to `Activity.request(attributes:content:pushType:)`, `update(_:)` and `end(_:dismissalPolicy:)`. Sets `staleDate` to the next boundary. Ends leftover activities from an earlier launch through `Activity<WorkoutActivityAttributes>.activities`. Reads the in-app off setting from the `WorkoutStore`.
- `FitnessTimer/Timing/TimerSession.swift`: take the controller in `init` and call it in `start`, `pause`, `resume`, `reset`, `startRest`, `addRound`, `removeRound`, and when `reconcile` crosses a phase boundary or reaches `.completed`. Update the call sites: `FitnessTimer/App/FitnessTimerApp.swift`, `FitnessTimerWatch/FitnessTimerWatchApp.swift`, `FitnessTimer/Features/TimerPreviews.swift`, `FitnessTimerWatch/WatchPreviews.swift` and `FitnessTimerTests/SessionFixture.swift`.
- `FitnessTimer/Intents/` (from [App Intents](app-intents-siri.md)): make `PauseTimerIntent` and `ResumeTimerIntent` also conform to `LiveActivityIntent` so they run in the app process. Do not use the names `PauseWorkoutIntent` / `ResumeWorkoutIntent`; App Intents has protocols with those names.
- `FitnessTimerWidgets/WorkoutLiveActivity.swift` (new): `ActivityConfiguration(for: WorkoutActivityAttributes.self)`, `DynamicIsland` regions, `.supplementalActivityFamilies([.small])`, `@Environment(\.activityFamily)`, `@Environment(\.isActivityFullscreen)` for StandBy, `@Environment(\.isDynamicIslandLimitedInWidth)` for limited width, `@Environment(\.isLuminanceReduced)` for Always-On. Clocks use `Text(timerInterval:pauseTime:countsDown:showsHours:)`.
- Strings: add the new keys to `FitnessTimer/Resources/Localizable.xcstrings` with reviewed translations. Check whether the extension needs the catalog in its own bundle.
- Tests: `FitnessTimerTests/WorkoutActivityStateTests.swift` (new) and additions to `FitnessTimerTests/TimerSessionTests.swift`.

### Steps

1. RED: in `WorkoutActivityStateTests.swift`, build the state for Intervals (30 s work, 30 s rest, 5 rounds, total 270 s) at a session elapsed time of 35 s: 3 s lead-in plus 32 s of activity. Assert `phase == .rest`, `round == 1`, `phaseEnd == now + 28 s`, `workoutEnd == now + 238 s` (270 − 32), `pausedAt == nil`. Add a Rest-mode work-phase case: `phaseEnd == nil`, `workoutEnd == nil`. Add a lead-in case: `phase == .preparing`. Run and confirm the failure.
2. GREEN: implement `WorkoutActivityState` from `TimerSnapshot.remainingSeconds` and `workoutRemainingSeconds`.
3. RED: in `TimerSessionTests.swift`, inject a recording fake controller. Assert that `start` records one `start`, `pause` records an `update` with `pausedAt != nil`, `reset` records `end`, and a boundary crossing (advance `ManualTimerClock`) records an `update` with the new phase. Assert no update on a 50 ms step inside one phase.
4. GREEN: add the protocol, the no-op and the calls in `TimerSession`. Call the controller only when `phaseIndex` or `status` changes, not on every 50 ms refresh.
5. REFACTOR: move boundary detection into one private method shared with cue emission.
6. Add the widget target, the attributes, the views and the Info.plist key. Run the fast checks and a build.
7. RED: `PauseTimerIntent().perform()` pauses the injected session (`status == .paused`) and the fake controller records an update. GREEN: add the `LiveActivityIntent` conformance and wire `Button(intent:)` in the views.
8. RED/GREEN: the in-app off setting stops `start` from requesting an activity.

### Verification

- `swiftformat --lint .`, `swiftlint lint --strict`, targeted tests locally; the full `Scripts/verify.sh` gate on iOS and watchOS runs in Xcode Cloud.
- iPhone simulator with a Dynamic Island: start EMOM and lock the simulator. Check the Lock Screen and the compact, minimal and expanded presentations. Confirm the digits move while locked. Rotate to landscape for the limited-width layout.
- Pause from the Lock Screen button, then reopen the app. The session must be paused.
- After a boundary while suspended, confirm the out-of-date fallback text.
- CarPlay: Xcode simulator, I/O > External Displays > CarPlay. Check the `.small` layout. Buttons do nothing in CarPlay by design.
- Run in German, Russian and Japanese; check for cut-off text.
- Physical device: StandBy (charging, landscape, Night Mode), the Always-On display, the Apple Watch Smart Stack copy and the Mac menu bar. These cannot be verified in a simulator. Report them honestly.

## Research

### Platform availability

- ActivityKit: iOS 16.1+, iPadOS 17+. Interactive buttons and `LiveActivityIntent`: iOS 17+. Smart Stack copy: iOS 18 / watchOS 11+. CarPlay and macOS Tahoe copy: iOS 26+. Not available on watchOS directly.
- `ActivityFamily.small` is the watchOS Smart Stack and CarPlay family; `.medium` is iOS and macOS.
- iOS 26: WWDC25 "What's new in widgets" names only `.supplementalActivityFamilies([.small])` for CarPlay and no Live Activity rendering change for Liquid Glass. `activityBackgroundTint(_:)` still applies.
- HIG (changed October 13, 2026): limited-width layouts must fit a 28 pt circle; Lock Screen height 84–160 pt; standard Lock Screen margin 14 pt; Smart Stack sizes match watch widgets (for example 176 × 72.5 pt on 42 mm). Animations are at most two seconds and do not run on the reduced-luminance Always-On display.
- Static and dynamic data together must not exceed 4 KB. The extension has no network access.

### Entitlements, capabilities and Info.plist keys

- `NSSupportsLiveActivities = true` on the app target.
- No entitlement for Live Activities. App Group entitlement only if shared state is added.
- The widget extension needs its own bundle identifier and provisioning in Xcode Cloud.

### App Review and policy notes

- Guideline 2.5.16: widgets, extensions and notifications must relate to the app's content. A workout timer qualifies.
- HIG: tasks with a clear start and end, under eight hours; no ads; end immediately when the task ends; let people turn it off in the app; offer an App Shortcut that starts it (FIT TMR's "Start" App Shortcuts start the workout, which starts the Live Activity).
- The Live Activity must not imply phone/watch synchronization. The Smart Stack view is a copy of the iPhone session.

### Open questions

- Product decision: accept the change to "foreground only" for display only, with no sound?
- Keep the session across a relaunch so Lock Screen buttons work after the system ends the app? This conflicts with "sessions are in memory only".
- Which countdown is primary in the compact view for EMOM and Intervals: workout remaining (always right) or time to the next boundary (goes out of date first)? This document recommends workout remaining.
- The HIG says a tap on the Smart Stack copy opens the watch app when one exists. FIT TMR's watch app has its own, separate timer. Can the tap target be set to the iPhone app instead (earlier research pointed to "Launching your app from a Live Activity")? Not verified.
- Default on or off? Strava and StrongLifts show it by default; Apple warns against Live Activities that appear unexpectedly.

### Sources

- [HIG: Live Activities](https://developer.apple.com/design/human-interface-guidelines/live-activities) (read through the page data, 2026-10-31)
- [HIG: Action button](https://developer.apple.com/design/human-interface-guidelines/action-button)
- [Displaying live data with Live Activities](https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities) (Apple)
- [ActivityFamily](https://developer.apple.com/documentation/widgetkit/activityfamily) (Apple)
- [NSSupportsLiveActivities](https://developer.apple.com/documentation/bundleresources/information-property-list/nssupportsliveactivities) (Apple)
- [Text.init(timerInterval:pauseTime:countsDown:showsHours:)](https://developer.apple.com/documentation/swiftui/text/init(timerinterval:pausetime:countsdown:showshours:)) (Apple)
- [LiveActivityIntent](https://developer.apple.com/documentation/appintents/liveactivityintent) (Apple)
- [Apple sample: Emoji Rangers](https://developer.apple.com/documentation/widgetkit/emoji-rangers-supporting-live-activities-interactivity-and-animations)
- [WWDC24 10068 Bring your Live Activity to Apple Watch, notes](https://wwdcnotes.com/documentation/wwdc24-10068-bring-your-live-activity-to-apple-watch/)
- [WWDC25 278 What's new in widgets, notes](https://wwdcnotes.com/documentation/wwdc25-278-whats-new-in-widgets/)
- [Using App Intents in Live Activity to pause a timer](https://developer.apple.com/forums/thread/783557) (Apple Developer Forums; the poster fixed it with `LiveActivityIntent` and shared state)
- [App Review Guidelines 2.5.16](https://developer.apple.com/app-store/review/guidelines/)
- [Strava Live Activities on iOS](https://support.strava.com/en-us/articles/15401559-strava-live-activities-on-ios)
- [StrongLifts: Live Activities and Dynamic Island](https://support.stronglifts.com/article/126-apple-live-activities-and-dynamic-island)
- [Flighty: Live Activities and widgets](https://flighty.com/help/live-activities-widgets)
- [Just Timers (App Store)](https://apps.apple.com/us/app/just-timers/id1453573845)
- [Prime Timer (App Store)](https://apps.apple.com/cd/app/prime-timer-just-one-button/id6753709271)
- [GymTimerPro (GitHub)](https://github.com/AlejandroEsteveMaza/GymTimerPro)
- [angelf4/pomodoro-timer (GitHub)](https://github.com/angelf4/pomodoro-timer)
- [Interval Workout & HIIT Timer (App Store)](https://apps.apple.com/app/id6757612687)
