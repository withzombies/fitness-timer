# Spoken cues

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Do | iPhone, iPad | Medium | None | None |

## Executive summary

The phone tells the athlete what comes next, out loud: "Rest", "Round 3", "Complete". The athlete does not need to look at the screen.

A beep says "something changed", but not what. In EMOM and Intervals the athlete must look at the screen to know if the next phase is work or rest, or which round starts. With the phone on the floor across the room, or in the middle of a heavy set, that look is not possible. CrossFit athletes, people who run circuits with music in their headphones, and coaches who run the timer for a class all have this problem.

We recommend this feature. At each phase change the phone speaks one or two words in the app's language, over the athlete's music, then the music returns to full volume. The 3-2-1 stays as beeps. A new "Voice cues" button sits next to the sound and haptics buttons, so the athlete can turn voice on or off. Effort is about one week. It does not change any product constraint: speech plays only while the workout is in front, like the beeps. Apple Watch is not in scope.

The largest risk is sound quality, not code. Speech must not cut the transition tone, must not leave the music quiet after it ends, and must not talk over VoiceOver for blind athletes. Each of these needs a test on a real iPhone with music playing.

## Design guidance

- **Where it appears.** A third cue button, "Voice cues", in the existing row of cue buttons on the setup screen and the running screen (haptics, voice, sound). On narrow phones the row already moves next to START; the third button moves with it. The setting is stored like sound and haptics.
- **Default.** Off on first launch, so existing athletes do not get a surprise. Product owner to confirm.
- **Before start.** The button shows its state with an icon and an accessibility value ("On"/"Off"). Tapping it while on setup plays nothing; a sample is not needed.
- **Running.** At each boundary the athlete hears the tone, then the words. What is spoken:
  - EMOM: "Round N" at each new minute.
  - Intervals: "Rest" at the start of rest, "Round N" at the start of work.
  - Rest mode: "Rest" when rest starts, "Work" when the next set starts.
  - AMRAP: nothing until the end.
  - Every mode: "Complete" at the end.
  - The 3-2-1 stays as beeps; do not speak numbers.
- **Paused.** Speech stops at once. Nothing is spoken on resume.
- **Finished or reset.** "Complete" is the last word. Reset stops speech at once.
- **Sound off.** Voice is independent of sound and haptics, like haptics today. When both sound and voice are off, the existing "Sound muted" row stays. Product owner to confirm whether voice should follow the sound button instead.
- **VoiceOver on.** The app does not speak. VoiceOver gives the same words through [VoiceOver announcements](voiceover-announcements.md). The button stays visible but its hint says VoiceOver speaks instead (draft string to add if the product owner wants it).
- **Unavailable.** If no voice exists for the language, fall back to the system default voice. No error message.
- **Copy.** All spoken words already exist in the String Catalog with reviewed translations. Use "Complete", not "Done": the "Done" key is a button label and is "OK" in Spanish, French and Brazilian Portuguese. The only new string is the button label "Voice cues" (draft translation; a reviewer must approve it).

  | Language | Work | Rest | Round %lld | Complete | Voice cues (new, draft) |
  | --- | --- | --- | --- | --- | --- |
  | English | Work | Rest | Round 3 | Complete | Voice cues |
  | Spanish | Trabajo | Descanso | Ronda 3 | Completado | Avisos por voz |
  | German | Belastung | Erholung | Runde 3 | Abgeschlossen | Sprachansagen |
  | French | Effort | Repos | Tour 3 | Terminé | Annonces vocales |
  | Italian | Lavoro | Recupero | Round 3 | Completato | Annunci vocali |
  | Brazilian Portuguese | Esforço | Descanso | Rodada 3 | Concluído | Avisos por voz |
  | Russian | Нагрузка | Отдых | Раунд 3 | Завершено | Голосовые подсказки |
  | Japanese | 運動 | 休憩 | ラウンド3 | 完了 | 音声案内 |
  | Korean | 운동 | 휴식 | 3라운드 | 완료 | 음성 안내 |
  | Simplified Chinese | 训练 | 休息 | 第 3 轮 | 已完成 | 语音提示 |
  | Traditional Chinese | 訓練 | 休息 | 第 3 回合 | 已完成 | 語音提示 |

- **Visual language.** The new button copies the existing cue buttons in `CueButtons`: 56 × 56 pt, chalk (`#F4F2EE`) SF Symbol on near-black (`#0B0B0C`) with a 2 pt outline. Suggested symbols: `waveform` (on) and a slashed variant (off); confirm in SF Symbols. No orange or blue: those mean work and rest.
- **Accessibility.** Label "Voice cues", value "On"/"Off", like the haptics button. Speech is an extra channel, never the only one: the screen, beeps and haptics still show every change. Respect the system speech rate only if a public setting exists; otherwise use the default rate.
- **iPhone, iPad, Apple Watch.** iPhone and iPad are the same; on iPad the voice button also shows when haptics is hidden. Apple Watch: not in scope; the watch keeps beeps and haptics.
- **What not to do.** Do not speak every second. Do not speak motivational phrases. Do not stop or pause the athlete's music; lower it briefly. Do not speak while VoiceOver runs. Do not speak when the app is in the background.
- **Apple guidance.** [Human Interface Guidelines: Playing audio](https://developer.apple.com/design/human-interface-guidelines/playing-audio).

## Background

### What this feature enables

- **EMOM across the room.** A CrossFit athlete runs a 12-minute EMOM with the phone on a box three metres away. At each minute the phone beeps and says "Round 7". The athlete knows the round without counting.
- **Intervals with headphones.** A runner on a treadmill runs Intervals 60/30 with music in AirPods. The music dips and the phone says "Rest", then "Round 4". The athlete never looks down.
- **Coach with a class.** A coach runs the timer on an iPad connected to the gym speaker. The class hears "Rest" and "Round 2" with the beeps.

**The Apple technology in plain words.** `AVSpeechSynthesizer` turns text into speech on the device, with no network. The app makes an *utterance* (the text, a voice and a rate) and asks the synthesizer to speak it. The system owns the voices. An *audio session* tells iOS how the app's sound mixes with other apps. FIT TMR's session uses `.playback` with `.mixWithOthers`, so beeps play over music. *Ducking* lowers other audio while the app speaks. When the synthesizer does not use the app's audio session, the system makes a separate session for speech and handles mixing and ducking. VoiceOver is a separate screen reader with its own speech, so the app must not speak twice when VoiceOver runs. No permission or usage text is needed.

### How other apps do it

- **Seconds Pro (Runloop).** The App Store listing says voice cues announce each interval by name and "warn you before the next one starts"; beeps and bells are options. Cues lower the music, which returns when the cue ends. A review says "Text to speech is something only this app offers for the interval ending notification." Release notes fix "audio not reducing for intervals" and a "warning last interval speech" bug. *Copy:* speak the next interval name; lower music briefly. *Avoid:* ducking bugs; test ducking on each iOS release.
- **SmartWOD Timer (SmartWOD GmbH).** A CrossFit timer with "Motivational sound and voice cues". Release notes say music keeps playing and is lowered automatically when cues sound "so intervals aren't missed". A reviewer likes the voice because it feels like a competition. *Copy:* lower, not stop, the music. *Avoid:* motivational phrases; FIT TMR stays factual.
- **Apple Workout Voice Feedback (watchOS 8 and later).** Siri announces progress, such as each mile or the halfway point, at the moments the Workout app would tap the wrist. Announcements play through headphones and lower other audio. It is a switch in Settings > Workout. *Copy:* speak at the same moments as the haptic, and make it a simple switch.
- **Nike Run Club.** Nike's help page says audio feedback gives "run metric updates without distractions"; the athlete picks time, distance or pace and how often. It has a 3, 6 or 9 second start countdown. *Copy:* let the athlete choose; keep the number of spoken items small.
- **Runkeeper.** The help page lists audio stats on time or distance triggers and explains ducking: "the volume of your music will become softer during the audio cue", then returns. *Copy:* say in help text that music dips and returns.
- **Tabata Pro (devbyjonni/Tabata, open source).** A Swift 6 SwiftUI HIIT timer whose README lists a "voice guide" that signals work and rest, haptics, and a "testable audio engine". It uses `ContinuousClock` to limit drift. *Copy:* keep speech behind a testable interface, as FIT TMR already does for sound and haptics. The README gives no formal licence, so read it for ideas only.

**Lessons for FIT TMR**

- Speak the next phase or round, not numbers and not slogans.
- Lower the music, never stop it, and bring it back at once.
- Speak at the same moments as the existing tone and haptic.
- Make voice one simple on/off button.
- Test ducking on a device with music after every iOS update.

### Why we would do it

- A phone in a pocket, on the floor or across the room is often not seen. A spoken phase name works without a look.
- Every comparable timer above offers voice; athletes expect it.
- The cue pipeline is pure: `TimerEngine.cue(from:to:)` returns one cue per boundary, and `TimerSession` plays it. A new channel does not change timing.
- All spoken words already have reviewed translations in 11 languages.
- No permission, no entitlement, no Info.plist change.

### Why we might not

- `AudioCuePlayer` activates and deactivates the audio session around each sound. An utterance that runs past the deactivation can fail or be cut. The plan below gives speech its own system session.
- Speech can duplicate VoiceOver. The app must not speak twice.
- Forum reports say other audio can stay ducked after speech. This needs a device test.
- A third cue button adds width to a row that already moves on narrow phones.

### How it fits FIT TMR today

- `TimerCue` in `FitnessTimer/Timing/TimerEngine.swift` has `.countdown(Int)`, `.transition` and `.completion`. `.transition` carries no phase or round, so speech needs a richer case. `TimerSnapshot` already has `phase` and `round`.
- `AudioCuePlayer` (`FitnessTimer/Services/AudioCuePlayer.swift`) implements `CuePlaying` and activates the `.playback`/`.mixWithOthers` session around each sound.
- Haptics are a separate injected channel: `HapticPlaying` in `FitnessTimer/Timing/TimerDependencies.swift`, adapters `HapticFeedbackPlayer` (`FitnessTimer/Services/HapticFeedbackPlayer.swift`) and `WatchHapticPlayer` (`FitnessTimerWatch/WatchPlatformServices.swift`). Speech can follow the same pattern.
- `TimerSession` (`FitnessTimer/Timing/TimerSession.swift`) holds `isSoundEnabled` and `isHapticsEnabled`, stored through `WorkoutStore` (`FitnessTimer/Persistence/WorkoutStore.swift`, keys `workout.soundEnabled` and `workout.hapticsEnabled`).
- The cue buttons are `CueButtons` in `FitnessTimer/Features/TimerTheme.swift`, used by `WorkoutSetupView.swift` and `RunningWorkoutView.swift`.
- `TimerPhase.title` gives the localized phase names; "Round %lld" and "Complete" are in `FitnessTimer/Resources/Localizable.xcstrings` (see [localization](localization.md)).

## Technical plan

The earlier plan proposed a `CompositeCuePlayer` and a `CuePreferences` type. The [iPhone haptics](iphone-haptics.md) work chose a simpler design: one injected protocol per channel and one setting per channel. This plan follows that design.

### Changes to this repository

- `FitnessTimer/Timing/TimerEngine.swift`: change `TimerCue.transition` to `.transition(to: TimerPhase, round: Int)`. `cue(from:to:)` already has the `to` snapshot. Update `SoundAsset(cue:)` in `FitnessTimer/Domain/SoundAsset.swift`, `HapticFeedback(cue:)` in `FitnessTimer/Domain/HapticFeedback.swift`, and the existing tests. [VoiceOver announcements](voiceover-announcements.md) use the same change; do it once, in whichever feature ships first.
- `FitnessTimer/Domain/SpokenCue.swift` (new, `nonisolated`, `Sendable`, pure): maps `(TimerCue, WorkoutMode)` to an optional `LocalizedStringResource` using the rules in Design guidance. [VoiceOver announcements](voiceover-announcements.md) reuse it.
- `FitnessTimer/Timing/TimerDependencies.swift`: add `@MainActor protocol SpeechPlaying { var isScreenReaderRunning: Bool { get }; func speak(_ text: LocalizedStringResource); func stop() }`.
- `FitnessTimer/Services/SpeechCuePlayer.swift` (new, iOS only): owns an `AVSpeechSynthesizer` with `usesApplicationAudioSession = false`, so the system manages a separate session that ducks other audio and does not touch the `AudioCuePlayer` activation sequence. `isScreenReaderRunning` reads `UIAccessibility.isVoiceOverRunning`. Voice language follows the app's current localization.
- `FitnessTimer/Timing/TimerSession.swift`: add `isVoiceEnabled` stored through `WorkoutStore` (new key `workout.voiceEnabled`). In `reconcile`, after the sound, call `speech.speak` when voice is on, VoiceOver is off and `SpokenCue` gives text. `cancelUpdates()` and turning voice off call `speech.stop()`.
- `FitnessTimer/Persistence/WorkoutStore.swift`: add the `voiceEnabled` key and property.
- `FitnessTimer/Features/TimerTheme.swift` (`CueButtons`): add the voice button with identifier `voice.toggle`. Check the narrow-row layout in `RunningWorkoutView.swift` and `WorkoutSetupView.swift`.
- `FitnessTimer/App/FitnessTimerApp.swift`: inject `SpeechCuePlayer()`. `FitnessTimerWatch/FitnessTimerWatchApp.swift` injects a silent player. `SilentPreviewServices` in `FitnessTimer/Features/PreviewSupport.swift` must conform to the new protocol as a silent player; both `TimerPreviews.swift` and `WatchPreviews.swift` use it.
- `FitnessTimer/Resources/Localizable.xcstrings`: add "Voice cues" with reviewed translations.
- Tests: `FitnessTimerTests/TimerEngineTests.swift`, `SoundAssetTests.swift`, `TimerSessionHapticsTests.swift`, `TimerSessionTests.swift`, `WorkoutStoreTests.swift`, plus `SpokenCueTests.swift` and `TimerSessionSpeechTests.swift` (new). Add a `RecordingSpeechPlayer` to `FitnessTimerTests/SessionFixture.swift`. Add UI checks in `FitnessTimerUITests/CueControlTests.swift`, `SetupLayoutTests.swift` and `LanguageLayoutTests.swift` for `voice.toggle`.
- No `FitnessTimer.xcodeproj/project.pbxproj`, entitlement or Info.plist change. `AVSpeechSynthesizer` needs no usage description.

### Steps

1. RED: in `TimerEngineTests`, assert that the Intervals boundary into rest returns `.transition(to: .rest, round: 1)` and the next work boundary returns `.transition(to: .work, round: 2)`. Run and confirm the failure. GREEN: extend the enum and fill it in `cue(from:to:)`. Fix `SoundAsset`, `HapticFeedback` and their tests.
2. RED: `SpokenCueTests` with an explicit locale. Assert "Rest" for `.transition(to: .rest, round: 2)` in Intervals, "Round 3" for `.transition(to: .work, round: 3)` in EMOM and Intervals, "Work" in Rest mode, "Complete" for `.completion`, nothing for `.countdown` and nothing for AMRAP transitions. GREEN: implement.
3. RED: `TimerSessionSpeechTests` with the fake clock and `RecordingSpeechPlayer`. Assert one `speak` per boundary when voice is on; none when voice is off; none when `isScreenReaderRunning` is true; `stop()` on pause, reset, background and when voice is turned off. GREEN: wire `TimerSession`.
4. RED/GREEN: `WorkoutStoreTests` for the new key with default off.
5. Implement `SpeechCuePlayer` and the button. Run the UI layout tests in English, German, Russian and Japanese. Preview adapters must stay silent.
6. REFACTOR while green.

### Verification

- Run the fast local checks and the targeted unit and UI tests; the full `Scripts/verify.sh` gate and `swift test` run in the cloud.
- On an iPhone with Music playing: beeps mix, speech lowers Music for the utterance only, and Music returns to full volume.
- Turn on VoiceOver: the app does not speak, and VoiceOver gives one announcement per boundary.
- Spanish and Japanese device language: the voice speaks the right language.
- On the watch: existing haptics and beeps are unchanged.

## Research

### Platform availability

- `AVSpeechSynthesizer`: iOS 7+, watchOS 2+. With `usesApplicationAudioSession = false`, "the system creates a separate audio session to automatically manage speech, interruptions, and mixing and ducking". `duckOthers` on the app session is the alternative; Apple limits ducking to a few seconds, and ducking ends only at deactivation.
- Minimum OS is 26.0, so no availability checks are needed.

### Entitlements, capabilities and Info.plist keys

- None. Personal Voice would need authorization and is not used.
- Speech in the background would need the `audio` background mode; this plan speaks only in the foreground. See [background cues](background-cues.md).

### App Review and policy notes

- Ducking must be short. One or two spoken words comply.
- No review guideline applies to spoken timer cues.

### Open questions

- Should speech wait for the transition tone to finish? `preUtteranceDelay` can offset it; measure on a device.
- Does `usesApplicationAudioSession = false` leave Music ducked after speech on iOS 26 and 27? Forum reports differ; check on a device.
- Default on or off? Should voice follow the sound button? Product owner decides.
- Speak "Round N of M" in Intervals? The catalog has "Round %lld of %lld"; it is longer.

### Sources

- [AVSpeechSynthesizer](https://developer.apple.com/documentation/avfaudio/avspeechsynthesizer) (Apple)
- [usesApplicationAudioSession](https://developer.apple.com/documentation/avfaudio/avspeechsynthesizer/usesapplicationaudiosession) (Apple)
- [AVAudioSession.CategoryOptions.duckOthers](https://developer.apple.com/documentation/avfaudio/avaudiosession/categoryoptions-swift.struct/duckothers) (Apple)
- [Other audio stays ducked after AVSpeechSynthesizer](https://developer.apple.com/forums/thread/759553) (Apple Developer Forums)
- [Seconds Pro Interval Timer](https://apps.apple.com/us/app/seconds-pro-interval-timer-for-hiit-tabata/id363978811) (App Store)
- [SmartWOD Timer – WOD Clock](https://apps.apple.com/us/app/smartwod-timer-wod-clock/id1248966041) (App Store)
- [watchOS 8: Siri voice feedback during workouts](https://9to5mac.com/2021/07/19/watchos-8-siri-on-apple-watch-voice-feedback-workout/) (9to5Mac)
- [How do I change my NRC app settings?](https://www.nike.com/help/a/nrc-settings) (Nike Help)
- [The audio stat guide](https://help.runkeeper.com/en/hc/the-audio-stat-guide) (Runkeeper Help)
- [devbyjonni/Tabata](https://github.com/devbyjonni/Tabata) (GitHub README)
