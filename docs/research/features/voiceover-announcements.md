# VoiceOver announcements

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Do | iPhone, iPad | Small | None | None |

## Executive summary

A blind or low-vision athlete who uses VoiceOver hears "Rest", "Round 3" and "Complete" at each phase change, not only the beeps.

VoiceOver is the screen reader built into iPhone and iPad. Today it reads FIT TMR's clock and labels well, but nothing tells the athlete that the phase changed from work to rest or that a new round started. The athlete hears a beep and must stop, find the phone and swipe to the phase label to learn what happened. That is not possible in the middle of a set.

We recommend this feature. At each phase change the app asks VoiceOver to say the same short words as [spoken cues](spoken-cues.md). Sighted athletes hear nothing new; when VoiceOver is off, the announcement goes nowhere. Effort is one or two days, and less if spoken cues ship first, because both share the same new information about each phase change. No setting, permission or product decision is needed.

The largest risk is noise. VoiceOver also reads the running clock, and an announcement can be cut or can cut other speech. The words must be short, the end-of-workout announcement must not be lost, and the result must be checked on a real iPhone with VoiceOver, because the simulator does not prove it.

## Design guidance

- **Where it appears.** Nowhere on screen. It is speech from VoiceOver only. No button and no setting: VoiceOver users turn it on by using VoiceOver.
- **Before start.** Nothing. The existing START label and the 3-second lead-in stay as they are.
- **Running.** At each boundary VoiceOver says:
  - EMOM: "Round N".
  - Intervals: "Rest" at the start of rest, "Round N" at the start of work.
  - Rest mode: "Rest" when rest starts, "Work" when the next set starts.
  - AMRAP: nothing until the end.
  - Every mode: "Complete" at the end, with high priority so it is not lost.
  - Countdown seconds stay as beeps. Do not announce 3, 2, 1.
- **Paused.** Nothing is announced by the app; the Pause button already changes its label.
- **Finished or reset.** "Complete" at the end. Reset announces nothing; focus returns to setup.
- **VoiceOver off.** Nothing happens; the system drops the announcement. Spoken cues, if on, speak instead.
- **Copy.** Reuse existing catalog keys with reviewed translations. Use "Complete", not "Done": "Done" is a button label and reads "OK" in Spanish, French and Brazilian Portuguese. No new strings.

  | Language | Work | Rest | Round %lld | Complete |
  | --- | --- | --- | --- | --- |
  | English | Work | Rest | Round 3 | Complete |
  | Spanish | Trabajo | Descanso | Ronda 3 | Completado |
  | German | Belastung | Erholung | Runde 3 | Abgeschlossen |
  | French | Effort | Repos | Tour 3 | Terminé |
  | Italian | Lavoro | Recupero | Round 3 | Completato |
  | Brazilian Portuguese | Esforço | Descanso | Rodada 3 | Concluído |
  | Russian | Нагрузка | Отдых | Раунд 3 | Завершено |
  | Japanese | 運動 | 休憩 | ラウンド3 | 完了 |
  | Korean | 운동 | 휴식 | 3라운드 | 완료 |
  | Simplified Chinese | 训练 | 休息 | 第 3 轮 | 已完成 |
  | Traditional Chinese | 訓練 | 休息 | 第 3 回合 | 已完成 |

- **Visual language.** No visual change. The screen already shows the phase name in Barlow Condensed, in orange (`#FF6B1A`) for work and blue (`#4DA3FF`) for rest on near-black (`#0B0B0C`). The announcement is the audio twin of that label, so the phase is never shown by colour alone.
- **Accessibility.** This is the accessibility feature. Keep the clock's "updates frequently" trait. Keep the phase label's accessibility value. Do not move VoiceOver focus at a phase change; the athlete keeps control of focus.
- **iPhone, iPad, Apple Watch.** iPhone and iPad are the same. Apple Watch is not in this plan; its running view already marks the clock as updating frequently and shows the phase label. A watch follow-up would need its own device test.
- **What not to do.** Do not announce every second. Do not use high priority for every announcement; it interrupts other speech and cannot be interrupted. Do not speak through the speech synthesizer as well as VoiceOver. Do not announce when the app is in the background.
- **Apple guidance.** [Human Interface Guidelines: VoiceOver](https://developer.apple.com/design/human-interface-guidelines/voiceover).

## Background

### What this feature enables

- **Blind athlete, Intervals.** A blind athlete runs Intervals 40/20 with VoiceOver on and the phone on a bench. At each change VoiceOver says "Rest" or "Round 5", so the athlete knows what the beep meant.
- **Low-vision lifter, Rest mode.** A low-vision lifter uses Rest mode with VoiceOver. When rest ends VoiceOver says "Work", and the lifter starts the next set without finding the phone.
- **Coach with VoiceOver.** A blind coach runs an EMOM for a group and hears "Round 8" without touching the screen.

**The Apple technology in plain words.** VoiceOver speaks the element under the athlete's finger or focus. An app can also ask VoiceOver to speak a short text at any time with an *announcement*. In SwiftUI the app posts `AccessibilityNotification.Announcement("Rest").post()`. The announcement goes to the running assistive technology, such as VoiceOver; when none runs, nobody hears it. A priority on the text decides what happens when other speech is queued. Apple says high priority interrupts other speech and cannot be interrupted once it starts; lower priorities are easier to skip or interrupt. The app must localize the text. No permission is needed.

### How other apps do it

- **Tabata Stopwatch Pro (listed on AppleVis as Tabata Workout Timer; developer site parabolicriver.com).** An AppleVis reviewer says the app is "completely accessible with voiceover", "All buttons are clearly labeled", and that during the workout the app "does not require voiceover". The developer description says the app has "voice support that announces intervals". *Copy:* every phase change has a spoken signal, so the athlete does not need to touch the screen. *Avoid:* relying on old evidence; the review was tested on iOS 11.4 and does not say what happens when VoiceOver and the app voice both speak.
- **Seconds Pro (Runloop).** An AppleVis reviewer (iOS 17.5.1, app 3.22.3) says "Most buttons are clearly labeled" and reports "minor accessibility issues": a time field looked dimmed. The developer says the app "Speaks your interval names". *Copy:* spoken interval names. *Avoid:* unclear field states; FIT TMR's tap-to-edit steppers need clear VoiceOver values.
- **OneBusAway for iOS (open source).** `StopPageView.swift` posts `AccessibilityNotification.Announcement` when the departure list changes without a visible focus change. A code comment says it does this to "Announce dynamic changes that otherwise mutate the list silently". Each announcement is a short localized string with a translator comment. *Copy:* announce a silent state change with a short localized phrase.
- **MBTA Go (open source).** `ToastModifier.swift` sets `accessibilitySpeechAnnouncementPriority = .high` on a toast message and posts it as an announcement. *Copy:* use high priority only for a message that must not be lost, as FIT TMR does for "Complete".
- **Apple Workout Voice Feedback.** Not a VoiceOver feature, but it shows the timing rule: Siri speaks at the moments the Workout app would tap the wrist. *Copy:* announce at the same moment as the tone and haptic.

**Lessons for FIT TMR**

- Announce only state changes that the screen shows but VoiceOver does not say.
- Keep each announcement to one or two words, localized, with a translator comment.
- Use high priority only for the end of the workout.
- Speak once: VoiceOver or the app voice, never both.

### Why we would do it

- VoiceOver users hear digits but not phase changes today. An announcement at each boundary gives the missing context.
- The cue pipeline is pure: `TimerEngine.cue(from:to:)` returns one cue per boundary. A new channel does not change timing.
- All words already have reviewed translations.
- Small change, no setting, no permission, no product constraint.

### Why we might not

- Speech can duplicate the app voice. When VoiceOver runs, the app must not also speak through `AVSpeechSynthesizer` (see [spoken cues](spoken-cues.md)).
- Announcements can be cut by other VoiceOver speech, such as the clock. Only device tests show the real result.
- No comparable timer app was found that documents VoiceOver announcements; the closest public examples are non-fitness open-source apps.

### How it fits FIT TMR today

- `FitnessTimer/Features/TimerDisplay.swift` and `FitnessTimerWatch/WatchRunningView.swift` mark the clock with `.accessibilityAddTraits(.updatesFrequently)` and give it a spoken time value.
- The phase label has the accessibility identifier `timer.phase` and a localized value in `TimerDisplay.swift`, `WorkoutView.swift`, `RunningWorkoutView.swift` and the watch views. `FitnessTimerUITests/PhaseAccessibilityTests.swift` checks it.
- No code posts an announcement today.
- `TimerCue.transition` (`FitnessTimer/Timing/TimerEngine.swift`) does not carry the new phase or round. The change in [spoken cues](spoken-cues.md) adds them.

## Technical plan

### Changes to this repository

- `FitnessTimer/Timing/TimerEngine.swift`: the `TimerCue.transition(to:round:)` change from [spoken cues](spoken-cues.md). Do it once, in whichever feature ships first.
- `FitnessTimer/Domain/SpokenCue.swift` (new, shared with [spoken cues](spoken-cues.md)): maps a cue and mode to an optional `LocalizedStringResource`.
- `FitnessTimer/Timing/TimerDependencies.swift`: add `@MainActor protocol CueAnnouncing { func announce(_ text: LocalizedStringResource, highPriority: Bool) }`.
- `FitnessTimer/Services/VoiceOverCueAnnouncer.swift` (new): builds an `AttributedString`, sets `accessibilitySpeechAnnouncementPriority = .high` for completion and leaves the default for transitions, then posts `AccessibilityNotification.Announcement`.
- `FitnessTimer/Timing/TimerSession.swift`: in `reconcile`, when cues are emitted and `SpokenCue` gives text, call `announce`. This does not depend on the sound, haptics or voice settings: VoiceOver users chose VoiceOver.
- `FitnessTimer/App/FitnessTimerApp.swift`: inject `VoiceOverCueAnnouncer()`. The watch app and preview adapters inject a no-op.
- No new strings, no `FitnessTimer.xcodeproj/project.pbxproj`, entitlement or Info.plist change.
- Tests: `FitnessTimerTests/TimerSessionAnnouncementTests.swift` (new) with a `RecordingAnnouncer` in `FitnessTimerTests/SessionFixture.swift`.

### Steps

1. Land the `TimerCue.transition(to:round:)` change and `SpokenCue` (steps 1 and 2 in [spoken cues](spoken-cues.md)) if they are not on `main`.
2. RED: `TimerSessionAnnouncementTests` with the fake clock and a recording fake. Run Intervals 30/30 × 2. Assert "Rest" at 33 s, "Round 2" at 63 s, and "Complete" with high priority at 93 s; nothing for countdown seconds; nothing after `setForeground(false)`. Run and confirm the failure.
3. GREEN: add the protocol and the call in `TimerSession`.
4. Implement `VoiceOverCueAnnouncer` and wire it. The preview adapter `SilentPreviewServices` in `FitnessTimer/Features/PreviewSupport.swift` must stay silent.
5. REFACTOR while green.

### Verification

- Run the fast local checks and the targeted unit tests; the full `Scripts/verify.sh` gate and `swift test` run in the cloud.
- Turn on VoiceOver on a physical iPhone: one announcement per boundary, "Complete" not lost, no duplicate speech with spoken cues on. Simulator VoiceOver output is not proof.
- Repeat in one more language, for example Spanish.
- Report honestly if no device test was possible.

## Research

### Platform availability

- `AccessibilityNotification.Announcement`: iOS 17+, watchOS 10+. Priority comes from `accessibilitySpeechAnnouncementPriority` on an `AttributedString`.
- Minimum OS is 26.0, so no availability checks are needed.

### Entitlements, capabilities and Info.plist keys

- None.

### App Review and policy notes

- No review guideline applies. Accessibility support is a quality item.

### Open questions

- Should the announcement give the round in every mode, or only in EMOM and Intervals? Decide with the spoken text in [spoken cues](spoken-cues.md).
- Does the clock's "updates frequently" speech cut a default-priority announcement? Check on a device.
- Should the watch get the same announcements later? Needs a device test on watchOS.

### Sources

- [AccessibilityNotification.Announcement](https://developer.apple.com/documentation/accessibility/accessibilitynotification/announcement) (Apple)
- [WWDC23 10036: Build accessible apps with SwiftUI and UIKit](https://developer.apple.com/videos/play/wwdc2023/10036/) (Apple)
- [Tabata Workout Timer](https://mail.applevis.com/apps/ios/health-fitness/tabata-workout-timer) (AppleVis)
- [Seconds Pro Interval Timer](https://mail.applevis.com/apps/ios/sports-activities/seconds-pro-interval-timer) (AppleVis)
- [OneBusAway iOS, StopPageView.swift](https://github.com/OneBusAway/onebusaway-ios/blob/main/OBAKit/Stops/StopPage/StopPageView.swift) (GitHub)
- [MBTA Go, ToastModifier.swift](https://github.com/mbta/mobile_app/blob/main/iosApp/iosApp/Utils/Modifiers/ToastModifier.swift) (GitHub)
- [watchOS 8: Siri voice feedback during workouts](https://9to5mac.com/2021/07/19/watchos-8-siri-on-apple-watch-voice-feedback-workout/) (9to5Mac)
