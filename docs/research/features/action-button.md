# Action button

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Do | iPhone with an Action button, Apple Watch Ultra | Small | [App Intents](app-intents-siri.md), [Controls](controls.md), [Watch controls](watch-controls.md) | None |

## Executive summary

An athlete can set the Action button on the side of an iPhone or an Apple Watch Ultra to "Start Rest". One press and hold starts the rest timer, without looking at the screen or finding the app.

Between sets, the athlete wants the rest timer at once. Today they must unlock the phone or raise the wrist, open FIT TMR, pick Rest and tap START. A physical button is the fastest way, and it works with sweaty or chalky hands. Only people with these devices benefit; others see no change.

We recommend this work as part of [controls](controls.md), [watch controls](watch-controls.md) and [App Intents](app-intents-siri.md). The Action button runs a control or an App Shortcut, so it needs almost no new code: one or two days for a hint text, device checks and the App Store text. Only the person can assign the button; FIT TMR cannot do it for them. There is no open product decision beyond the "Start Rest" meaning in [App Intents](app-intents-siri.md).

The largest risk is that we cannot test it without the hardware. The button does not exist in the simulator. Some people also report Action button problems on Apple Watch Ultra with watchOS 26, which we cannot fix.

## Design guidance

- **Where it appears.** iPhone: Settings > Action Button, then Controls (a FIT TMR control) or Shortcut (a FIT TMR App Shortcut). Apple Watch Ultra: Settings > Action Button on the watch, then a FIT TMR watch control or a shortcut. FIT TMR shows nothing new in its own screens.
- **What a press does.** iPhone: press and hold runs the action. The Dynamic Island shows the control's symbol, in the control's tint colour. FIT TMR then opens and the timer starts. Apple Watch Ultra: a press runs the watch control and the watch app opens.
- **Labels.** People see the label in Settings. Apple's rule: begin with a verb, present tense, no articles, three words or fewer. "Start Rest" fits. "Start last workout" fits.
- **Hint text.** iPhone shows a short hint when the person presses the button. Write it with a verb.

  | Key | en | es | de | fr | it | pt-BR | ru | ja | ko | zh-Hans | zh-Hant |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | Start Rest (exists) | Start Rest | Descansar | Erholung starten | Passer au repos | Avvia recupero | Descansar | Начать отдых | 休憩開始 | 휴식 시작 | 开始休息 | 開始休息 |
  | Hold to start rest (new, draft) | Hold to start rest | Mantén pulsado para descansar | Halten, um Erholung zu starten | Maintenez pour passer au repos | Tieni premuto per il recupero | Segure para descansar | Удерживайте, чтобы начать отдых | 長押しで休憩開始 | 길게 눌러 휴식 시작 | 按住开始休息 | 按住開始休息 |
  | Hold to start last workout (new, draft) | Hold to start last workout | Mantén pulsado para el último entrenamiento | Halten für letztes Workout | Maintenez pour la dernière séance | Tieni premuto per l'ultimo allenamento | Segure para o último treino | Удерживайте для последней тренировки | 長押しで前回のワークアウト | 길게 눌러 마지막 운동 | 按住开始上次训练 | 按住開始上次訓練 |

  New entries are drafts and need native review in the String Catalog.
- **States.**
  - *Before start:* press → the system unlock prompt if the phone is locked (to confirm on a device), then FIT TMR opens with the three-second lead-in.
  - *Running:* press → FIT TMR opens on the running workout. It does not restart it. In Rest mode during work, "Start Rest" starts the recovery.
  - *Paused:* press → FIT TMR opens on the paused workout.
  - *Finished:* press → a new workout starts.
  - *Unavailable:* no stored workout → FIT TMR opens at setup with a short message. On devices without the button, nothing appears.
- **Visual language.** The system draws everything. FIT TMR supplies the symbol and the orange `#FF6B1A` tint (shown in the Dynamic Island). The screen that opens is the normal FIT TMR running screen: `#0B0B0C` background, chalk `#F4F2EE`, Barlow Condensed digits, orange work, blue `#4DA3FF` rest.
- **Accessibility.** The button is a good fit for people who find small targets hard. The label and hint are what VoiceOver reads in Settings. No information is in colour alone.
- **iPhone, iPad and Apple Watch.** iPad has no Action button. iPhone runs the phone's control or App Shortcut and controls only the phone timer. Apple Watch Ultra runs the watch's own control and controls only the watch timer. Never suggest that one button controls both devices.
- **What not to do.** Do not offer an action that only opens FIT TMR; the system already offers "Open App". Do not add screens that repeat the system's Action button set-up guidance. Do not use a second press to stop a workout; Apple says to put "stop" in the app.
- **Human Interface Guidelines:** [Action button](https://developer.apple.com/design/human-interface-guidelines/action-button) and [Controls](https://developer.apple.com/design/human-interface-guidelines/controls).

## Background

### What this feature enables

- **Rest without looking.** A lifter finishes a set of squats, presses and holds the iPhone Action button on the way back to the bench, and the recovery countdown starts.
- **Wrist only.** A trail runner with an Apple Watch Ultra does hill repeats with no phone. A press on the Action button starts the watch's rest timer at the bottom of each hill.
- **Same workout each day.** An athlete assigns "Start last workout" and starts the daily EMOM with one press.

**The Apple technology in plain words.** The *Action button* is a programmable side button. On iPhone the person picks its function in Settings > Action Button. Two choices matter here: *Controls*, which runs a control from any app (the same control as in Control Center; see [controls](controls.md)), and *Shortcut*, which runs a shortcut, including an App Shortcut from FIT TMR (see [App Intents](app-intents-siri.md)). The app cannot assign itself. Apple states that controls can go on the Action button "on devices with an Action button". Third-party reports say the button exists on iPhone 15 Pro and later Pro models and on the iPhone 16 family and later; no Apple page with a full model list was found. On Apple Watch Ultra the person sets the button in Settings > Action Button. From watchOS 26, controls from a watch app can go on the Ultra Action button. On the Ultra, press and hold opens Quick Switch or the Siren, so apps do not get that gesture.

### How other apps do it

- **Apple Clock ("Set Timer" on iPhone).** Apple's guidance uses it as the model: the action does not open Clock; it asks for a duration and then starts a Live Activity with the countdown ([HIG: Action button](https://developer.apple.com/design/human-interface-guidelines/action-button)). A Shortcuts "Start Timer" action with a fixed duration can also go on the button and works on a locked or unlocked phone ([BGR](https://bgr.com/2208560/iphone-screen-set-timer-without-opening-app-how/)).
  - Works: one press, one clear result, visible progress.
  - Avoid: we cannot skip opening the app, because FIT TMR is foreground only. Copy the fixed-duration idea: "Start Rest" uses the stored rest time with no question.
- **Apple Workout on Apple Watch Ultra.** The first press opens Workout or starts a chosen workout. A second press performs "a secondary action based on the selected workout". Pressing the Action and side buttons together pauses ([Apple Support](https://support.apple.com/HT213335)). The Stopwatch choice works the same way: press to start, press again for a lap.
  - Works: the second press advances the task; it never stops it.
  - Copy: if FIT TMR ever gets a second-press action, make it "Add round" or "Start rest", never "Stop".
- **MySwimPro on Apple Watch Ultra.** People set the Action to "Workout" and the app to MySwimPro. During a guided swim, a press at the wall marks the rep complete and records a manual split, shown briefly on screen ([MySwimPro help](https://support.myswimpro.com/en/articles/16498380-using-the-action-button-on-apple-watch-ultra-to-mark-split-times)).
  - Works: a single, learnable action in the middle of hard effort, with brief on-screen confirmation.
  - Avoid for now: the "Workout" choice is for workout apps; FIT TMR has no workout session (see [HealthKit workout session](healthkit-workout-session.md)). Whether that choice needs one is not verified.
- **Prime Timer (iPhone).** "Control Buttons to start or stop your timer right from Control Center or with your iPhone's Action Button" ([App Store](https://apps.apple.com/cd/app/prime-timer-just-one-button/id6753709271)).
  - Works: one control serves both places. Copy this.

**Lessons for FIT TMR**

- The Action button is a place for our controls and App Shortcuts, not a separate feature.
- Use a fixed, stored duration; do not ask questions after the press.
- Labels: verb first, three words or fewer.
- Any second-press behaviour must advance the workout, never stop it.
- The watch "Workout" choice is out of scope while FIT TMR has no workout session.

### Why we would do it

- One press to start a rest matches the gym use case.
- The Ultra Action button gives the independent watch app a fast start without a complication.
- It reuses the controls and intents; there is almost no extra code.

### Why we might not

- Only some devices have the button.
- It depends on [controls](controls.md), [watch controls](watch-controls.md) and [App Intents](app-intents-siri.md). Without them, nothing can be assigned.
- Users report watchOS 26 Action button problems on Apple Watch Ultra (see Sources). They are outside the app's control.
- We cannot test it in the simulator.

### How it fits FIT TMR today

- FIT TMR has no controls, no App Intents and no App Shortcuts, so nothing can be assigned yet.
- Rest mode and its default 90-second rest come from `WorkoutConfiguration.defaults(for:)` in `FitnessTimer/Domain/WorkoutConfiguration.swift`; the stored rest time comes from `WorkoutLibrary` in `FitnessTimer/Persistence/WorkoutLibrary.swift`.
- The watch app (`FitnessTimerWatch/`) runs its own session and has no extension.

## Technical plan

### Changes to this repository

- None beyond [controls](controls.md), [watch controls](watch-controls.md) and [App Intents](app-intents-siri.md), except:
- In each `ControlWidgetButton` in `FitnessTimerWidgets/` (new), add `.controlWidgetActionHint(_:)` with the hint text from the String Catalog.
- Add the hint strings to `FitnessTimer/Resources/Localizable.xcstrings` with reviewed translations for all 11 languages.
- Mention the Action button in `README.md` and in the App Store text when controls ship.

### Steps

1. Ship the controls and the intents.
2. Add the action hints. They are configuration on the control; there is no logic to test. `Scripts/tests/test_source_strings.py` and `Scripts/tests/test_string_catalog.py` cover the new strings.
3. Run the device checks below and record the results.

### Verification

- iPhone with an Action button: assign "Start Rest". Check the hint text, the Dynamic Island symbol and tint, and the unlock prompt on a locked phone.
- Assign the "Start last workout" App Shortcut through the Shortcut choice and check the same states.
- Apple Watch Ultra: assign the watch control. Physical device only. Report it as not verified if no Ultra is available.
- Cannot verify on a simulator: the Action button.

## Research

### Platform availability

- iPhone: controls on the Action button from iOS 18. Shortcut assignment from iOS 17.
- Apple Watch Ultra: watchOS 26 places watch-app controls on the Ultra Action button.
- Not supported on iPad (HIG).

### Entitlements, capabilities and Info.plist keys

- None beyond the controls and App Intents.

### App Review and policy notes

- Same as [controls](controls.md).

### Open questions

- Does a locked iPhone ask for authentication before the control opens the app? Expected yes; check on a device.
- Do watch controls on the Ultra Action button support a second-press action, or only the "Workout" choice? Unknown.
- Does the Ultra "Workout" Action button choice require a HealthKit workout session? Unknown; see [HealthKit workout session](healthkit-workout-session.md).

### Sources

- [HIG: Action button](https://developer.apple.com/design/human-interface-guidelines/action-button) (read through the page data, 2026-10-31)
- [HIG: Controls](https://developer.apple.com/design/human-interface-guidelines/controls) (Action button hint text, Dynamic Island display)
- [Controls collection: "On devices with an Action button, people can place a controls action in the Action button"](https://developer.apple.com/documentation/widgetkit/controls-collection)
- [Creating controls to perform actions across the system](https://developer.apple.com/documentation/widgetkit/creating-controls-to-perform-actions-across-the-system)
- [controlWidgetActionHint(_:)](https://developer.apple.com/documentation/swiftui/controlwidgettemplate)
- [Shortcuts User Guide: run shortcuts with the Action button (Apple Support)](https://support.apple.com/guide/shortcuts/apdfea15680b/ios)
- [Use the Action button on Apple Watch Ultra models (Apple Support)](https://support.apple.com/HT213335)
- [Cult of Mac: iPhone Action button models](https://www.cultofmac.com/how-to/iphone-action-button)
- [WWDC25 334: What's new in watchOS 26 (transcript index)](https://nonstrict.eu/wwdcindex/wwdc2025/334/)
- [heise: watchOS 26 Action button problems on Apple Watch Ultra](https://heise.de/-11089620)
- [Apple sample: Accelerating app interactions with App Intents (Action button on Apple Watch Ultra)](https://developer.apple.com/documentation/appintents/acceleratingappinteractionswithappintents)
- [MySwimPro: Action button split times](https://support.myswimpro.com/en/articles/16498380-using-the-action-button-on-apple-watch-ultra-to-mark-split-times)
- [BGR: set a timer without opening the app](https://bgr.com/2208560/iphone-screen-set-timer-without-opening-app-how/)
- [Prime Timer (App Store)](https://apps.apple.com/cd/app/prime-timer-just-one-button/id6753709271)
