# External display (TV timer)

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Done 2026-10-31 | Do | iPhone, iPad (iOS 27+) | — | None | None |

## Executive summary

When a coach mirrors the phone to the gym TV, the TV shows a large, clean timer that the whole room can read. The phone keeps all the buttons and acts as the remote.

Group classes and CrossFit boxes run one clock for the room. Before this feature, the TV showed a copy of the phone screen, with the small buttons and the setup fields. Coaches, class members and people who train at home with a TV have this problem.

The feature is done for iOS 27 and later. A person opens Control Center, chooses Screen Mirroring and picks an Apple TV or AirPlay TV, or connects a display with a cable. The TV then shows the ready screen, the 3-2-1 lead-in, the running clock, the pause and the finish. On iOS 26 the TV shows a normal mirror of the phone. The app has no AirPlay button of its own: a test on a device showed that the button sent only the sound to the TV.

The largest open risk is the check on a real Apple TV. Nobody has yet confirmed on a device that the TV picture replaces the mirror, that the beeps play on the TV without clipping, that text stays inside the visible area of the TV, or what the TV shows when the phone locks. The simulator cannot attach an external display, so these checks need the owner's hardware.

## Design guidance

The design below shipped. Use it as the rule for future changes.

- **Where it appears.** Nowhere in the app. The person starts it from Control Center > Screen Mirroring, or with a cable. Do not add a button or a hint in the app (see "What not to do").
- **Layout.** Full screen, no controls, no touch input. The content uses 90% of the width and height, so a 5% margin on each side stays clear of TV overscan. All text sizes scale with the TV height, so a 720p and a 4K TV look the same.
- **States.**
  - *Ready:* the "FIT TMR" wordmark in orange Barlow Condensed, with "READY" below it in the secondary grey. The TV does not show the phone's setup values or presets: they can be unsaved or private.
  - *Lead-in:* a caption with the mode and its summary (for example "EMOM · 10 × 1:00") at 70% opacity, "GET READY" (or "PAUSED"), and a very large orange 3, 2, 1.
  - *Running:* the caption, a round line ("Round 3 of 10" in EMOM and Intervals, or the AMRAP time so far), the large clock, the countdown prompt ("Next round in") and the progress bar. Rest and Intervals also show the phase label ("WORK", "REST"). AMRAP adds the round count in large orange digits. Each phase name shows once only.
  - *Intervals:* the whole TV turns orange for work and blue for rest, with near-black text. Other modes keep the near-black background with chalk text.
  - *Paused:* "PAUSED" replaces the phase label (Rest, Intervals) or the round line (EMOM, AMRAP), and the clock dims to 45% opacity.
  - *Finished:* a very large orange "DONE" and the completion summary.
  - *Unavailable:* on iOS 26, or on an iPad in Stage Manager extended-display mode, the TV shows what the system gives (a mirror or a second app window). The phone does not change.
- **Copy.** The TV uses only strings that already exist in the String Catalog. All 11 languages have reviewed text:

  | English | de | es | fr | it | pt-BR | ru | ja | ko | zh-Hans | zh-Hant |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | Ready | Bereit | Preparado | Prêt | Pronto | Pronto | Готово к старту | 待機中 | 대기 | 就绪 | 就緒 |
  | Get ready | Bereit machen | Prepárate | Préparez-vous | Preparati | Prepare-se | Приготовьтесь | 準備 | 준비 | 准备 | 準備 |
  | Work | Belastung | Trabajo | Effort | Lavoro | Esforço | Нагрузка | 運動 | 운동 | 训练 | 訓練 |
  | Rest | Erholung | Descanso | Repos | Recupero | Descanso | Отдых | 休憩 | 휴식 | 休息 | 休息 |
  | Paused | Pausiert | En pausa | En pause | In pausa | Pausado | Пауза | 一時停止中 | 일시 정지됨 | 已暂停 | 已暫停 |
  | Next round in | Nächste Runde in | Siguiente ronda en | Tour suivant dans | Prossimo round tra | Próxima rodada em | Следующий раунд через | 次のラウンドまで | 다음 라운드까지 | 距下一轮 | 距離下一回合 |
  | Done (finish) | Fertig | ¡Listo! | Fini | Fine | Fim | Финиш | 完了 | 완료 | 完成 | 完成 |

  "FIT TMR", "EMOM" and "AMRAP" are not translated. A new TV string must go through the String Catalog with a reviewed translation in all 11 languages.
- **Visual language.** Near-black background `#0B0B0C`, chalk text `#F4F2EE`, secondary grey `#A3A09A`, orange `#FF6B1A` for work and emphasis, blue `#4DA3FF` for rest. Barlow SemiBold for labels, Barlow Condensed Bold for digits. Cyrillic, Japanese, Korean and Chinese labels fall back to the system font; the digits stay in Barlow Condensed.
- **Accessibility.** The TV accepts no input and VoiceOver stays on the phone, so the phone keeps every label and value. On the TV, colour never carries meaning alone: in Intervals the phase word ("WORK", "REST") is always on screen with the colour, and a pause always shows "PAUSED". The TV view adds no animation of its own, so Reduce Motion needs no change; keep it that way. The TV text sizes follow the TV height; the effect of the phone's Dynamic Type setting on the TV scene is not verified.
- **iPhone, iPad and Apple Watch.** iPhone and iPad use the same TV view. On iPad, the setting that allows the TV scene also allows a second app window; both windows share the one running timer (not verified on a device). Apple Watch has no TV output.
- **What not to do.**
  - Do not put controls, the setup form or the scrolling round list on the TV. The round list text is too small to read across a room.
  - Do not add an in-app AirPlay button. On a device it moved only the sound. Apple's guidance also says to use only Apple-provided AirPlay symbols in custom controls.
  - Do not add a "use Screen Mirroring" hint under START. The hint crowded START and pushed it off screen on 393 × 852-point phones with long text.
  - Do not repeat the phase name. Show "REST" or "PAUSED" once.
  - Do not use fixed point sizes on the TV. Scale every size with the screen.
- **Human Interface Guidelines:** [AirPlay](https://developer.apple.com/design/human-interface-guidelines/airplay). It says to support both AirPlay streaming and mirroring, and to keep the app usable while AirPlay is active.

## Background

### What this feature enables

- **CrossFit class.** A coach programs a 12-minute EMOM on the phone, mirrors it to the box TV and starts it. Twelve athletes read the round and the seconds from across the room. The coach pauses from the phone when someone needs help with a bar.
- **Home garage gym.** A person with an Apple TV on the wall mirrors an Intervals workout. The whole TV turns orange for work and blue for rest, so they see the phase from the rower without reading the digits.
- **Small studio with a cable.** A trainer connects an iPad to a projector with a USB-C to HDMI adapter. The projector shows the timer; the iPad stays on the trainer's stand.

**The Apple technology, in plain words.** When an iPhone mirrors to a TV, iOS normally copies the phone screen. An app can ask iOS for a separate, view-only screen on the TV instead. From iOS 27 the app must register this TV screen ahead of time, as a "scene accessory". When a display connects, iOS shows the app's TV view in place of the copy. The TV view cannot receive touches. The phone screen stays as it is. The app must also say that it supports more than one scene; without that setting, iOS silently keeps the plain mirror.

### How other apps do it

- **Seconds Interval Timer and Seconds Pro (Runloop).** The App Store release notes say "Added countdown screen for external displays", "Increased size of text in external display" and "Fixed timer on external displays". *Works:* a separate TV screen, with text sized up after release. *Copy:* a dedicated lead-in on the TV (FIT TMR shows the 3-2-1). *Avoid:* nothing specific is public. An AppleVis listing is reported to mention AirPlay mirroring and a privacy mode that hides client timers; that page returned an error, so this is not verified.
- **PushPress Workout Timer.** The App Store page says "Pair this app with your TV (using an Apple TV)" to make a large clock for the gym. A release note says the current time shows in the lower-left corner of the AirPlay screen when mirroring from iPad. An Apple Watch app controls start, pause and reset. *Works:* the TV is the clock and other devices are remotes. *Copy:* the phone as the remote. *Avoid:* the listing is English only.
- **Power Interval Timer.** A third-party listing describes a native Apple TV (tvOS) app, AirPlay casting and "Optimized TV layouts for large displays", for "group workouts and gyms". *Works:* TV-specific layouts. *Avoid for now:* a native tvOS app is a separate target; see [tvOS app](tvos-app.md).
- **The WOD Timer.** The product page says you can "AirPlay it to the gym TV" and "the display scales so the back row can still read it." *Copy:* text that scales with the screen. FIT TMR does this.
- **SmartWOD Timer and Pulse: Interval Timer.** Both cast with Chromecast (Pulse also with AirPlay). SmartWOD's notes say a person can choose if the sound plays on the TV or the phone. Pulse says the Chromecast remote pauses and resumes "on both TV and phone in sync". *Copy:* a clear answer to where the sound plays. FIT TMR has not confirmed this yet.

**Lessons for FIT TMR**

- Make the TV a view-only clock and keep the phone as the remote. Shipped.
- Scale all TV text with the screen. Shipped after the first build showed small labels.
- Show nothing private on the TV. The ready screen shows the wordmark, not the setup or presets.
- Decide where the beeps play. This is the open Apple TV check.
- A native Apple TV app is a different, larger feature. Keep it separate.

### Why we would do it

- One timer for the whole room is the main group-class need.
- The app already derives time from one clock and one session. The TV view adds no timing logic.
- No entitlement, permission or usage text is needed.
- Comparable timers list TV output as a feature.

### Why we might not

- It works only on iOS 27 and later. iOS 26 keeps the plain mirror.
- The simulator cannot attach an external display in Xcode 27, so every TV check needs a device.
- The multiple-scene setting also allows a second app window on iPad, which the layout tests do not cover.
- When the phone locks, the app leaves the foreground and the timer stops updating. A coach must keep the phone unlocked; the app keeps the screen awake while a workout runs.
- Screen Mirroring cannot be started by the app. The person must know to use Control Center.

### How it fits FIT TMR today

- `FitnessTimer/Features/ExternalTimerView.swift` draws the TV screen from the same `TimerSession` as the phone.
- `FitnessTimer/Features/TimerRootView.swift` registers it in the `ExternalDisplayAccessory` modifier, only on iOS 27 and later.
- `Configuration/FitnessTimer-Info.plist` sets `UIApplicationSupportsMultipleScenes` to YES.
- `FitnessTimer/App/FitnessTimerApp.swift` lets the app-level scene phase alone start and stop the session. The TV scene never changes it.
- `FitnessTimer/Domain/WorkoutStage.swift` holds `WorkoutStage`, `PhaseTint` and `RoundSubtitle`, which the phone and the TV share.
- `FitnessTimer/Features/TimerPreviews.swift` has TV previews at 1920 × 1080.
- The README "TV" paragraph tells people how to start it. The TestFlight note `TestFlight/WhatToTest.en-US.txt` asks testers to try it.

## Technical plan

### What was built

Merged into `main` as `8559c2e` on 2026-10-31, then changed by `dc9885d`, `8357393` and `01a534f`.

- `ExternalTimerView` shows the ready, lead-in, active (running and paused) and completed stages from `WorkoutStage`. It sets `allowsHitTesting(false)`, a dark colour scheme and a 90% content frame. A `scale` of TV height / 1000 sizes all text.
- `TimerDisplay` takes `textScale` and `promptScale`. The TV passes `2.5 * scale` and `4 * scale`, so the phase label and the countdown prompt grow with the screen (`01a534f`).
- `RoundSubtitle` returns nil in Rest mode and shows "Paused" only for EMOM and AMRAP, so no phase name repeats on the phone or the TV (`8357393`).
- `TimerRootView` attaches `sceneAccessory { ExternalNonInteractiveAccessory { ExternalTimerView(session:) } }` under `if #available(iOS 27, *)`. No UIKit scene delegate or `UIViewControllerRepresentable` host is needed.
- `UISceneConfigurations` stays an empty dictionary. The iOS 26 path with an app delegate and a scene delegate for `UIWindowSceneSessionRoleExternalDisplayNonInteractive` was not built (owner decision: iOS 27+ only).
- Removed (`dc9885d`): the `AVRoutePickerView` button beside the cue buttons, the Screen Mirroring hint under START, their strings and `AirPlayControlTests`. The hint-overflow bug on 393 × 852-point phones closed with them.

### Tests and evidence

- Unit: `FitnessTimerTests/WorkoutStageTests.swift` (stage, tint and round line with the fake clock) and `FitnessTimerTests/TimerDisplayMetricsTests.swift`.
- UI: `FitnessTimerUITests/ForegroundTests.swift` (the clock resumes after the Home Screen with multiple scenes enabled), plus `LayoutTests`, `LaunchTests`, `LongTextLayoutTests`, `PoseLayoutTests` and `LanguageLayoutTests`.
- Each TV stage was rendered at 1920 × 1080 with `ImageRenderer` and reviewed.
- The full `Scripts/verify.sh` gate runs in Xcode Cloud.

### Follow-up work

Open tasks from `plans/active/external-display/tasks.md`, which need an Apple TV:

1. Delete and reinstall the app, then use Control Center > Screen Mirroring. Confirm the TV shows the timer view, not a mirror. A stale scene session can show a black screen until reinstall.
2. Run each mode through lead-in, work, rest, pause, reset and completion. Confirm the TV follows the phone.
3. Confirm the beeps play on the TV and are not clipped at 3, 2, 1. If they clip, first add a RED test, then keep the audio session active between cues in `FitnessTimer/Services/AudioCuePlayer.swift`.
4. Check overscan: text stays inside the TV's visible area.
5. Lock the phone and record what the TV shows.
6. iPad: confirm that a second window shares the running timer, and that Stage Manager extended display gives an interactive window.
7. After the device check passes, mention TV mode in the App Store listing.

### When to revisit the iOS 26 path

Build it only if many users stay on iOS 26. It needs an app delegate that returns a `UISceneConfiguration` with a scene delegate for the `windowExternalDisplayNonInteractive` role, a matching `UISceneConfigurations` entry in the Info.plist, and a `UIHostingController` that hosts `ExternalTimerView`.

### Not verified

- Anything on a real Apple TV, AirPlay TV or wired display.
- Lock behaviour, Stage Manager, and the effect of Dynamic Type on the TV scene.

## Research

### Platform availability

- `UISceneSession.Role.windowExternalDisplayNonInteractive`: iOS 16+. The content spans the full external screen. The scene accepts no input.
- iOS 27: an app receives the external scene only after it registers a scene accessory. SwiftUI offers `View.sceneAccessory(content:)` and `ExternalNonInteractiveAccessory` (confirmed in the Xcode 27.2 `SwiftUI.swiftinterface`). `onAvailabilityChange` reports a display. UIKit offers `UISceneAccessory`, `UISceneAccessoryRegistration` and `UIViewController.registerSceneAccessory(_:)`.
- `UIApplicationSupportsMultipleScenes` must be YES. Without it iOS keeps the app to one scene and mirrors it, with no error. Three community iOS 27 implementations set it.
- `UIScreen.didConnectNotification` and `didDisconnectNotification` are deprecated; use scenes.
- `UIScreen.overscanCompensation` and `overscanCompensationInsets` exist; the app uses its own 5% margin instead.
- `AVRoutePickerView` (iOS 11+) with `prioritizesVideoDevices` lists Apple TV first. On a device (2026-10-31) choosing an Apple TV moved only the audio for this app, which plays no video.
- On an M-series iPad with Stage Manager extended display, the system gives an interactive application scene. The non-interactive scene appears only in mirroring mode.
- Xcode 27 Device Hub has no external-display option for simulators, and `simctl io` screen ports stay black.
- AirPlay screen mirroring is reported to stop when the phone locks.

### Entitlements, capabilities and Info.plist keys

- `UIApplicationSceneManifest` > `UIApplicationSupportsMultipleScenes`: YES (set).
- `UISceneConfigurations`: empty (the iOS 27 accessory path needs no entry).
- No entitlement, usage description or App Group.

### App Review and policy notes

- No special guideline applies. The app stays fully usable without a display.
- Guideline 2.5.1: use the scene API for its purpose. The TV hides no control that the person needs; all controls stay on the phone.

### Open questions

- Do the beeps play on the TV during Screen Mirroring, and do they clip? Not confirmed.
- What does the TV show when the phone locks? Not recorded.
- Should the app limit iPad to one window? SwiftUI has no direct switch once multiple scenes are on.
- Answered: iOS 27 needs `UIApplicationSupportsMultipleScenes` YES. The TV shows the 3-second lead-in and the AMRAP round count. The in-app AirPlay picker does not start Screen Mirroring.

### Sources

- [Presenting content on a connected display (Apple)](https://developer.apple.com/documentation/uikit/presenting-content-on-a-connected-display)
- [View.sceneAccessory(content:) (Apple)](https://developer.apple.com/documentation/swiftui/view/sceneaccessory(content:))
- [UISceneAccessory (Apple)](https://developer.apple.com/documentation/uikit/uisceneaccessory)
- [UISceneSession.Role.windowExternalDisplayNonInteractive (Apple)](https://developer.apple.com/documentation/uikit/uiscenesession/role-swift.struct/windowexternaldisplaynoninteractive)
- [UIWindowSceneSessionRoleExternalDisplay manifest key (Apple)](https://developer.apple.com/documentation/bundleresources/information-property-list/uiapplicationscenemanifest/uisceneconfigurations/uiwindowscenesessionroleexternaldisplay)
- [UIScreen.overscanCompensation (Apple)](https://developer.apple.com/documentation/uikit/uiscreen/overscancompensation-swift.property)
- [AVRoutePickerView (Apple)](https://developer.apple.com/documentation/avkit/avroutepickerview)
- [HIG: AirPlay (Apple)](https://developer.apple.com/design/human-interface-guidelines/airplay)
- [Forum: External Display stops working at iOS 27 / Xcode 27](https://developer.apple.com/forums/thread/850825)
- [Forum: External Display Support in iOS App (Stage Manager answer)](https://developer.apple.com/forums/thread/738575)
- [Forum: External Window when Mirroring (SwiftUI)](https://developer.apple.com/forums/thread/719762)
- [Cindori: SwiftUI external display on iOS](https://cindori.com/developer/swiftui-external-display-ios)
- [Infuse community: external display freezes when the screen is off](https://community.firecore.com/t/external-display-freezes-when-screen-off/38734)
- [Seconds Interval Timer (App Store)](https://apps.apple.com/us/app/seconds-interval-timer/id475816966)
- [Seconds Pro Interval Timer (App Store)](https://apps.apple.com/us/app/seconds-pro-interval-timer/id363978811)
- [PushPress Workout Timer (App Store)](https://apps.apple.com/us/app/id826016623)
- [Power Interval Timer (MWM listing)](https://mwm.ai/apps/power-interval-timer/6758246007)
- [The WOD Timer (product page)](https://the-wod-timer.pages.dev/)
- [SmartWOD Timer (App Store)](https://apps.apple.com/us/app/smartwod-timer-wod-clock/id1248966041)
- [Pulse: Interval Timer (App Store)](https://apps.apple.com/app/id6761445290)
