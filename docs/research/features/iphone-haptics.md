# iPhone haptics

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Done 2026-10-31 | Do | iPhone, Apple Watch | — | None | None |

## Executive summary

The iPhone taps in the athlete's pocket at each cue: a light tap for each of 3, 2, 1, a heavy tap when the phase changes, and a success pattern at the end.

In a gym the phone often lies on a bench or sits in a pocket or an armband. Music, weights and other people make the beeps hard to hear. Before this feature the iPhone gave every cue as sound only, so an athlete who missed the beep missed the phase change. The Apple Watch app already tapped the wrist.

This feature is done and shipped on 2026-10-31. Haptics are on at first launch. A haptics button next to the sound button turns them off. Sound and haptics are independent, so an athlete can mute the beeps and keep the taps. The button does not show on hardware without haptics, such as most iPads. Apple Watch now has the same separate on/off control.

What is still not proven is how the taps feel on a real iPhone, and what happens with the Ring/Silent switch on or with System Haptics turned off. Apple does not document either case. These need a device check and a written result.

## Design guidance

This section records the shipped design and the rules for later changes.

- **Where it appears.** On the setup screen and the running screen, in the row of cue buttons: haptics first, then sound. When the mode labels leave no room, as on narrower phones, the row sits next to START. On Apple Watch, "Turn off haptics" / "Turn on haptics" is a row in the controls page, under the sound row.
- **Before start.** The button shows its state with an icon (`iphone.radiowaves.left.and.right` on, `iphone.slash` off) and an accessibility value. Tapping it changes the stored setting at once.
- **Running.** Light tap at 3, 2 and 1 before each boundary; heavy tap at each phase change; system success pattern at the end. Taps play only while the workout is in front.
- **Paused.** No taps. Resume continues without a catch-up tap.
- **Finished or reset.** The success pattern is the last tap. Reset plays nothing.
- **Unavailable.** On hardware without haptics the button is hidden, not disabled. No message.
- **Background.** No taps while the phone is locked or another app is in front. Time stays correct on return. See [background cues](background-cues.md) for the planned locked-screen option.
- **Copy (shipped, reviewed).**

  | Language | Haptics (iPhone label) | On | Off | Turn on haptics (watch) | Turn off haptics (watch) |
  | --- | --- | --- | --- | --- | --- |
  | English | Haptics | On | Off | Turn on haptics | Turn off haptics |
  | Spanish | Vibración | Activada | Desactivada | Activar vibración | Desactivar vibración |
  | German | Haptik | Ein | Aus | Haptik einschalten | Haptik ausschalten |
  | French | Vibrations | Activées | Désactivées | Activer les vibrations | Désactiver les vibrations |
  | Italian | Vibrazione | Attivata | Disattivata | Attiva vibrazione | Disattiva vibrazione |
  | Brazilian Portuguese | Vibração | Ativada | Desativada | Ativar vibração | Desativar vibração |
  | Russian | Вибрация | Вкл. | Выкл. | Включить вибрацию | Выключить вибрацию |
  | Japanese | 振動 | オン | オフ | 振動をオン | 振動をオフ |
  | Korean | 진동 | 켬 | 끔 | 진동 켜기 | 진동 끄기 |
  | Simplified Chinese | 触感 | 开 | 关 | 打开触感 | 关闭触感 |
  | Traditional Chinese | 觸覺回饋 | 開啟 | 關閉 | 開啟觸覺回饋 | 關閉觸覺回饋 |

- **Visual language.** The button is a 56 × 56 pt SF Symbol in chalk (`#F4F2EE`) with a 2 pt rounded outline on the near-black background (`#0B0B0C`), the same as the sound button. It takes the phase ink on the running screen. No orange or blue fill; those mean work and rest.
- **Accessibility.** iPhone: label "Haptics", value "On"/"Off". Watch: the row text says the action. The state is never shown by the icon alone. The controls stay on screen at accessibility text sizes (checked by a UI test). Haptics add to sound and the screen; they never carry information alone.
- **iPhone, iPad, Apple Watch.** iPhone: UIKit feedback generators. iPad: most models have no haptics, so the button is hidden. Apple Watch: `WKHapticType` taps (click, start, success) with its own setting. Each device stores its own setting; there is no sync.
- **What not to do.** Do not tap every second of the whole workout. Do not use the success pattern for anything but the end. Do not make haptics follow the sound button. Do not show a disabled haptics button on iPad.
- **Apple guidance.** [Human Interface Guidelines: Playing haptics](https://developer.apple.com/design/human-interface-guidelines/playing-haptics).

## Background

### What this feature enables

- **Phone in the pocket.** An athlete runs Intervals 40/20 with the iPhone in a shorts pocket and loud gym music. At each change the phone taps hard; the 3-2-1 taps give warning.
- **Armband on a run.** A runner with the phone in an armband feels the light taps before each interval change, without headphones.
- **Quiet early session.** An athlete trains at 6 a.m. while others sleep. Sound off, haptics on: the phone on the floor buzzes at each round.

**The Apple technology in plain words.** A *haptic* is a short vibration from the Taptic Engine. The app asks for a pattern; the system plays it. UIKit gives *feedback generators*: `UIImpactFeedbackGenerator` plays a tap with a weight (light, medium, heavy), and `UINotificationFeedbackGenerator` plays success, warning or error patterns. `prepare()` wakes the engine for a short time so the next tap comes with less delay. Core Haptics (`CHHapticEngine`) plays custom patterns and reports whether the hardware supports haptics. The athlete can turn off System Haptics in Settings; Apple does not document how this setting and the Ring/Silent switch affect `UIFeedbackGenerator`. Haptics play only while the app runs in the foreground.

### How other apps do it

- **Seconds Pro (Runloop).** Release notes for 3.23 say haptic feedback on iPhone is stronger, with different feedback at the end of timers. Watch notes mention restored haptic alerts and a fix for "delay of alerts and haptic feedback". *Copy:* a distinct end pattern. *Avoid:* late taps; FIT TMR prepares the generators one second before each countdown.
- **Periodic Timer – Simple Repeat (Vladimir Kelin).** The listing says "Vibration, if sound is off", and version 4.7 added "Haptics on start/stop/pause in silent mode". *Copy:* haptics as a channel that works when sound does not. FIT TMR goes further and makes them independent.
- **Tabata Pro (devbyjonni/Tabata, open source).** A Swift 6 SwiftUI HIIT timer whose README lists "Haptics: vibration feedback" next to a voice guide. *Copy:* haptics as a standard part of a gym timer.
- **Apple Workout app.** watchOS taps the wrist at milestones; in watchOS 8 and later Voice Feedback speaks at the same moments. *Copy:* one moment, several channels: tap, sound and (later) speech.

**Lessons for FIT TMR**

- Give the end of a workout its own pattern.
- Prepare the hardware before the countdown so taps are on time.
- Let haptics work when sound is off.
- Use the same moments for every channel.

### Why we would do it

- A phone in a pocket or on a bench is often not heard. A tap works without a look or a sound.
- The HIG asks apps to pair haptics with sound and visuals and to let people turn haptics off.
- The cue pipeline is pure: `TimerEngine.cue(from:to:)` returns one cue per boundary, and `TimerSession` plays it. A new channel does not change timing.

### Why we might not

These risks were accepted when the feature shipped.

- Most iPads have no Taptic Engine. Apple lists iPad as unsupported for Core Haptics. The button must check capability and stay hidden.
- Apple does not document how the Ring/Silent switch or the System Haptics setting affects `UIFeedbackGenerator`. The device behaviour must be checked by hand.

### How it fits FIT TMR today

- `TimerEngine.cue(from:to:)` (`FitnessTimer/Timing/TimerEngine.swift`) returns one `TimerCue` per boundary.
- `HapticFeedback(cue:)` (`FitnessTimer/Domain/HapticFeedback.swift`) maps `.countdown` to `.lightImpact`, `.transition` to `.heavyImpact` and `.completion` to `.success`.
- `TimerSession` (`FitnessTimer/Timing/TimerSession.swift`) calls the injected `HapticPlaying` (`FitnessTimer/Timing/TimerDependencies.swift`). It has `isSoundEnabled` and `isHapticsEnabled` as two independent settings and `supportsHaptics` for the button.
- iPhone adapter: `HapticFeedbackPlayer` (`FitnessTimer/Services/HapticFeedbackPlayer.swift`). `hardwareSupportsHaptics(arguments:)` checks `CHHapticEngine.capabilitiesForHardware().supportsHaptics`; UI tests pass `-assumeHapticHardware` on simulators.
- Watch adapter: `WatchHapticPlayer` (`FitnessTimerWatch/WatchPlatformServices.swift`) maps to `WKHapticType` `.click`, `.start` and `.success`.
- Buttons: `CueButtons` in `FitnessTimer/Features/TimerTheme.swift` (identifier `haptics.toggle`); watch rows in `FitnessTimerWatch/WatchControlsView.swift`.
- Storage: `WorkoutStore` (`FitnessTimer/Persistence/WorkoutStore.swift`), key `workout.hapticsEnabled`, default on (see [stored settings](stored-settings.md)).

## Technical plan

### What was built

Built on branch `feature/iphone-haptics` and merged into `main` on 2026-10-31. The built design is simpler than the earlier plan:

- Haptics are a second injected dependency, `HapticPlaying`, not a child of a composite `CuePlaying`. `CuePlaying` and `AudioCuePlayer` did not change. No `CompositeCuePlayer` and no `CuePreferences` type exist.
- `.countdown(1)` uses the same light impact as 3 and 2. The earlier plan had a medium tap for 1.
- `TimerSession.reconcile` plays the haptic for each cue when haptics are on, and calls `prepare()` one second before each 3-2-1 (when `remainingSeconds` reaches 4). `HapticFeedbackPlayer` prepares again after each tap.
- On the watch, muting sound no longer stops haptics.
- The haptics setting is stored with the sound setting and restored at launch on iPhone and Apple Watch.
- Preview adapters stay silent.

Tests that cover it:

- `FitnessTimerTests/HapticFeedbackTests.swift`: the cue-to-pattern mapping.
- `FitnessTimerTests/HapticFeedbackPlayerTests.swift`: the hardware check and the `-assumeHapticHardware` argument.
- `FitnessTimerTests/TimerSessionHapticsTests.swift`: storage, independence from sound, foreground-only taps, completion, preparation timing and hardware reporting.
- `FitnessTimerUITests/CueControlTests.swift`: the two buttons toggle independently, stay reachable at accessibility text sizes, and the haptics button is hidden without haptic hardware.
- `FitnessTimerUITests/SetupLayoutTests.swift`, `LanguageLayoutTests.swift` and `SpanishLocalizationTests.swift` include `haptics.toggle`.

### Follow-up work

- If a distinct 3-2-1 pattern is wanted: move `HapticFeedbackPlayer` to a Core Haptics `CHHapticEngine` with `resetHandler` and `stoppedHandler` set before `start()`, and restart the engine after `.applicationSuspended` and `.audioSessionInterrupt`. Start with a failing `HapticFeedbackTests` case for the new pattern.
- When [spoken cues](spoken-cues.md) changes `TimerCue.transition` to carry the phase and round, update `HapticFeedback(cue:)` and its tests. The mapping itself stays the same.

### Not verified

- The feel and timing on a physical iPhone.
- Behaviour with the Ring/Silent switch on, and with Settings > Sounds & Haptics > System Haptics off. Apple does not document either.
- A physical iPad without haptics (the simulator path is covered by a UI test).

Device check: run Intervals on an iPhone and confirm taps at 3-2-1, a heavier tap at each boundary and the success pattern at the end. Repeat with Silent on, then with System Haptics off. Record the result in the plan context.

## Research

### Platform availability

- `UIFeedbackGenerator` subclasses: iOS 10+, UIKit only, `@MainActor`. `prepare()` reduces latency for a short time.
- `.sensoryFeedback(trigger:_:)`: iOS 17+, watchOS 10+. `.impact`, `.success` and `.warning` play only on iOS and watchOS. `.start` plays only on watchOS. The modifier reacts to view state and cannot be driven by a fake, so the generator behind a protocol was preferred.
- Core Haptics `CHHapticEngine`: iOS 13+. Apple lists iPad, iPod touch and Apple Vision Pro as devices without haptic support; check `supportsHaptics` first.
- Minimum OS is 26.0, so no availability checks are needed.

### Entitlements, capabilities and Info.plist keys

- None.

### App Review and policy notes

- The HIG asks apps to use system haptic patterns with their documented meaning and to let people turn haptics off. The success pattern is for a completed task, which matches the end of a workout.

### Open questions

- Does `UIFeedbackGenerator` play when the Silent switch is on, and when System Haptics is off? Unknown; record the device result.

### Sources

- [Playing haptics (HIG)](https://developer.apple.com/design/human-interface-guidelines/playing-haptics) (Apple)
- [UIFeedbackGenerator](https://developer.apple.com/documentation/uikit/uifeedbackgenerator) (Apple)
- [UINotificationFeedbackGenerator](https://developer.apple.com/documentation/uikit/uinotificationfeedbackgenerator) (Apple)
- [sensoryFeedback(trigger:_:)](https://developer.apple.com/documentation/swiftui/view/sensoryfeedback(trigger:_:)) (Apple)
- [SensoryFeedback.start](https://developer.apple.com/documentation/swiftui/sensoryfeedback/start) (Apple)
- [Preparing your app to play haptics](https://developer.apple.com/documentation/corehaptics/preparing-your-app-to-play-haptics) (Apple)
- [Detecting the System Haptics setting](https://developer.apple.com/forums/thread/128238) (Apple Developer Forums)
- [Seconds Pro Interval Timer](https://apps.apple.com/us/app/seconds-pro-interval-timer-for-hiit-tabata/id363978811) (App Store)
- [Periodic Timer – Simple Repeat](https://apps.apple.com/us/app/id933241656) (App Store)
- [devbyjonni/Tabata](https://github.com/devbyjonni/Tabata) (GitHub README)
- [watchOS 8: Siri voice feedback during workouts](https://9to5mac.com/2021/07/19/watchos-8-siri-on-apple-watch-voice-feedback-workout/) (9to5Mac)
