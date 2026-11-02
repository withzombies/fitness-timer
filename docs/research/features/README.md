# Feature research

This folder holds one document for each iPhone, iPad, Apple Watch or Apple TV feature that FIT TMR has built, could build, or set aside. Use it to decide what to build next and to brief the designer and the engineer who build it. Written 2026-10-31 against iOS/watchOS 26 as the minimum and iOS/watchOS 27 as the current release.

## Executive overview

FIT TMR is an offline workout timer. On iPhone a running workout keeps going while the phone is locked; the watch app works only while it is on the screen. Today it remembers each mode's setup and the cue settings, keeps named presets on iPhone and iPad, sets times with minute and second wheels, taps the wrist and the iPhone with haptics, shows the workout in a Live Activity, shows a full-screen timer on a TV (iOS 27 and later), and speaks 11 languages.

**What to build next.** These features make the timer easier to use mid-workout and do not change any product promise:

1. **VoiceOver announcements** (small): blind and low-vision athletes hear each phase change.
2. **Spoken cues** (medium): the phone says "Rest" or "Round 3", so nobody has to look at it.
3. **App Intents, Siri and Shortcuts** (medium): "Start my EMOM" by voice. This is the base for items 4 to 6.
4. **Controls** (large, adds the first extension): start a workout from Control Center or the Lock Screen.
5. **Watch controls** (large): the same controls on Apple Watch.
6. **Action button** (small after 4 and 5): one press on iPhone or Apple Watch Ultra starts the timer.

**The iPhone background is decided.** A running workout keeps going while the phone is locked: an HealthKit workout session that saves nothing to Health keeps the app running, the cues play, and the [Live Activity](live-activities.md) follows every phase. iOS refuses Live Activity updates from an app that only plays background audio, which is why audio alone is not enough. [AlarmKit](alarmkit.md) remains an option for a loud alarm at the end of rest. The watch is still foreground only; its answer is a [HealthKit workout session](healthkit-workout-session.md) that records workouts in Apple Health.

## Decisions needed

| Decision | Documents | Notes |
| --- | --- | --- |
| Record watch workouts in Apple Health and keep the watch app awake? | [HealthKit workout session](healthkit-workout-session.md) | Changes "no HealthKit session or extended runtime". Adds a privacy surface. |
| Keep a workout log? | [Session history](session-history.md) | Changes "no history". Open: the rule for Rest mode, the maximum number of entries. |
| Copy presets or a running workout between phone and watch? | [Preset sync](preset-sync.md), [Live session sync](live-session-sync.md) | Changes "no phone/watch sync". Open: opt-in or not. |
| What does "Start Rest" do from Siri, a control or the Action button? | [App Intents](app-intents-siri.md), [Controls](controls.md), [Action button](action-button.md) | The documents recommend the recovery countdown at once. |
| Spoken cues on or off at first launch, and do they follow the sound button? | [Spoken cues](spoken-cues.md) | The document proposes off, and independent of sound. |
| Keep the app available on Apple Vision Pro and Mac? | [Apple Vision Pro and Mac](vision-pro-and-mac.md) | Decide before the first App Store release. Test once, or turn availability off. |
| How to test Double Tap, which the simulator cannot deliver? | [Watch Double Tap](watch-double-tap.md) | Decided 2026-11-02: the device-only `FitnessTimerWatchDevice` test plan runs `WatchDoubleTapTests`; the simulator plan leaves the class out. |

## Status and recommended order

Status values: **Done** means merged to `main` and verified. **Set aside** means reviewed and not planned. Effort: Small is one or two days, Medium about a week, Large more than a week or a new target.

### Shipped

| Document | What a person gets | Status | Platforms |
| --- | --- | --- | --- |
| [Stored settings](stored-settings.md) | The app remembers the mode, each mode's setup and the cue settings | **Done** 2026-10-31 | iPhone, iPad, Apple Watch |
| [Presets](presets.md) | Save, load, start, rename and delete named setups | **Done** 2026-10-31 | iPhone, iPad |
| [iPhone haptics](iphone-haptics.md) | A tap with each countdown second, phase change and finish | **Done** 2026-10-31 | iPhone, Apple Watch |
| [External display](external-display.md) | A full-screen timer on a TV through AirPlay or a cable; the phone is the remote | **Done** 2026-10-31 (iOS 27+). Apple TV device checks open | iPhone, iPad |
| [Localization](localization.md) | 11 languages, with App Store screenshots in each | **Done** 2026-10-31. Native-speaker review open | iPhone, iPad, Apple Watch |
| [Watch Double Tap](watch-double-tap.md) | Pinch twice to press the main watch button | **Done** 2026-10-31. Device checks open; its UI tests run only in the device test plan | Apple Watch |
| [Live Activities and Dynamic Island](live-activities.md) | The workout on the Lock Screen and in the Dynamic Island, with cues, while the phone is locked | **Done** 2026-11-02. Health-declined path, calls and battery checks open | iPhone, iPad |
| [Duration wheel](duration-picker.md) | Set a time with minute and second wheels instead of typing seconds | **Done** 2026-11-01 | iPhone, iPad |

### Recommended: do next

| Order | Document | What a person gets | Recommendation | Effort | Depends on |
| --- | --- | --- | --- | --- | --- |
| 1 | [VoiceOver announcements](voiceover-announcements.md) | VoiceOver says each phase change | Do | Small | — |
| 2 | [Spoken cues](spoken-cues.md) | The phone says "Rest", "Round 3", "Complete" | Do | Medium | — |
| 3 | [App Intents, Siri, Shortcuts and Spotlight](app-intents-siri.md) | Start, pause and resume by voice or a shortcut | Do | Medium | Stored settings |
| 4 | [Controls](controls.md) | Start Rest or the last workout from Control Center and the Lock Screen | Do | Large | 3 |
| 5 | [Watch controls](watch-controls.md) | The same controls in the watch Control Center and Smart Stack | Do | Large | 3, 4 |
| 6 | [Action button](action-button.md) | One press on iPhone or Apple Watch Ultra starts the timer | Do | Small | 3, 4, 5 |

### Do later

| Document | What a person gets | Recommendation | Effort | Depends on |
| --- | --- | --- | --- | --- |
| [Widgets](widgets.md) | Preset launchers on the Home Screen, Lock Screen and StandBy | Do later | Medium (Large without an extension) | App Intents, Presets, Controls |
| [Watch complications](watch-complications.md) | Mode launchers on the watch face and in the Smart Stack | Do later | Medium | Widgets, Watch controls |
| [WorkoutKit export](workoutkit-export.md) | Send a workout to Apple's Workout app on the watch | Do later | Medium | — |

### Needs a product decision

| Document | What a person gets | Effort | Constraint it changes |
| --- | --- | --- | --- |
| [AlarmKit](alarmkit.md) | A loud system alarm at the end of rest, through Silent mode and Focus | Large | No background alerts |
| [HealthKit workout session](healthkit-workout-session.md) | Watch workouts recorded in Health; the watch app stays awake | Large | No HealthKit session or extended runtime |
| [Session history](session-history.md) | A log of finished workouts | Medium | No history |
| [Preset sync](preset-sync.md) | Presets copied between iPhone and Apple Watch | Large | No phone/watch sync |
| [Live session sync](live-session-sync.md) | One running workout shown and controlled on both devices | Large | No phone/watch sync; no HealthKit session |

### Not now

| Document | What a person gets | Why not now |
| --- | --- | --- |
| [Foundation Models workout parsing](foundation-models.md) | Type "20 minute AMRAP" to set up a workout | The steppers already take two or three numbers; App Intents covers voice |
| [Handoff](handoff.md) | Continue a setup from iPhone on iPad | Presets remove most re-entry; needs one Apple Account on both devices |

### Set aside

| Document | Idea | Reason |
| --- | --- | --- |
| [Camera rep counting](camera-rep-counting.md) | Count reps with the camera | The app counts time, not reps; accuracy on CrossFit movements is low |
| [tvOS app](tvos-app.md) | A native Apple TV app | The phone already drives a TV timer on iOS 27+ |
| [Apple Vision Pro and Mac](vision-pro-and-mac.md) | Native or "Designed for iPad" apps | No demand; one availability decision is open before release |
| [Now Playing](now-playing.md) | Pause with a headphone press | Takes the media controls from the athlete's music |
| [Background cues](background-cues.md) | Phase-change sounds while the phone is locked | Cues already play while locked during the workout session |
| [Silent audio keep-alive](silent-audio-keep-alive.md) | Play silence to keep the app running | iOS refuses Live Activity updates from an app that only plays background audio; silence now only fills the gaps between cues during a workout session |
| [Watch extended runtime](watch-extended-runtime.md) | Keep the watch app awake without a workout session | Apple reserves it for non-workout uses |
| [App Clips](app-clips.md) | Open a timer from a gym QR code | No URL route yet and no gym channel |
| [Picture in Picture](picture-in-picture.md) | A floating timer over other apps | Approved case by case; needs background audio |

## Product constraints that some features change

- README and AGENTS.md state: no history, no phone/watch sync, and the watch is foreground only and requests no HealthKit session or extended runtime. The iPhone keeps a running workout going in the background with an HealthKit workout session that saves nothing. Stored settings, presets and the Live Activity already exist.
- Each document names the constraint it changes in its status table. Update README and AGENTS.md in the same commit that changes the behavior.

## Shared infrastructure

Several features need the same three additions. Add each one once, with the first feature that needs it.

- An App Group, `group.dev.aquilon.fitnesstimer` (new), for data shared with extensions. The store uses `UserDefaults.standard` until the first extension needs shared data.
- The `FitnessTimerWidgets` extension target (exists, with the Live Activity) for controls and widgets too, and a matching watch extension (new) for watch controls and complications.
- App Intents in the app target. This also means removing `LM_SKIP_METADATA_EXTRACTION = YES` from `Configuration/Shared.xcconfig`.

## Document format

Every document has the same parts, in this order:

1. A status table: status, recommendation, platforms, effort, dependencies and the product constraint it changes.
2. **Executive summary** for a product owner: what a person gets, the gym problem, the recommendation and the largest risk. No code.
3. **Design guidance** for a designer: where the feature appears, every state, copy, FIT TMR's visual language, accessibility, platform differences and a link to the Human Interface Guidelines.
4. **Background**: what the feature enables, how other apps do it (at least three public examples and the lessons for FIT TMR), why we would do it, why we might not, and how it fits the code today.
5. **Technical plan** for an engineer: repository changes, RED–GREEN–REFACTOR steps and verification. For set-aside features: what it would take and when to revisit.
6. **Research**: platform availability, entitlements, App Review notes, open questions and the sources that were read.

To propose a new feature, add a document in this format and a row in the matching table above. Draft translations in design guidance are proposals; every new string still needs a reviewed translation in `FitnessTimer/Resources/Localizable.xcstrings` before it ships.
