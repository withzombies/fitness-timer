# Platform feature research

Each document describes one iPhone, iPad or Apple Watch platform feature that FIT TMR could use. Each has the same sections: What, Why, Why not, How, and Research (availability, entitlements, App Review notes, comparable implementations, sources). Written 2026-10-31 against iOS/watchOS 26 as the minimum and iOS/watchOS 27 as the current release.

## Starting point

The app is foreground only. It stores the selected mode, each mode's setup, the sound and haptics settings and, on iPhone and iPad, named presets in `UserDefaults` (no App Group yet). It plays haptic cues on iPhone and Apple Watch, and both apps are localized into 11 languages with locale-aware times. It has no App Intents, no widget extension, no App Group and no background cues. `TimerEngine` is pure, so every phase boundary of EMOM, AMRAP and Intervals can be computed up front from a `WorkoutConfiguration`. Most features below build on that.

## Recommended order

Status values: **Done** means merged and verified with `Scripts/verify.sh`. Everything else is not started.

| Order | Document | Recommendation | Depends on |
| --- | --- | --- | --- |
| 1 | [Persistence and presets](persistence-presets.md) | **Done** 2026-10-31. History not started | — |
| 2 | [App Intents, Siri, Shortcuts](app-intents-siri.md) | Do | 1 |
| 3 | [Controls and Action button](controls-action-button.md) | Do | 2 |
| 4 | [Live Activities and Dynamic Island](live-activities.md) | Do | 1, 2 |
| 5 | [Background cues](background-cues.md) | Do | — |
| 6 | [AlarmKit](alarmkit.md) | Do for Rest mode and completion | 4 |
| 7 | [Haptics and spoken cues](haptics-spoken-cues.md) | Haptics **Done** 2026-10-31. Spoken cues and VoiceOver announcements: do | — |
| 8 | [Watch Double Tap](watch-double-tap.md) | Do, small | — |
| 9 | [Widgets and complications](widgets-complications.md) | Do later | 1, 2 |
| 10 | [HealthKit workout session](healthkit-workout-session.md) | Needs product decision | — |
| 11 | [External display](external-display.md) | **Done** 2026-10-31 (iOS 27+), on `main`: TV timer through AirPlay mirroring or a cable; Apple TV check and a long-text hint fix open | — |
| 12 | [WorkoutKit export](workoutkit-export.md) | Do later | — |
| 13 | [Phone and watch sync](phone-watch-sync.md) | Presets: do later. Live session: not now | 1 |
| 14 | [Foundation Models](foundation-models.md) | Not now | 2 |
| 15 | [Localization](localization.md) | **Done** 2026-10-31: 11 languages, with App Store screenshots in each. Native review: do later | — |
| 16 | [Not recommended](not-recommended.md) | Do not do | — |

## Product constraints that some features change

- README and AGENTS.md state: foreground only, no background alerts, no history, no phone/watch sync, and the watch requests no HealthKit session or extended runtime. Presets and stored settings now exist (document 1).
- Documents 1, 4, 5, 6, 10 and 13 change one or more of these. Each one says so in its summary. Update README and AGENTS.md in the same commit that changes the behavior.

## Shared infrastructure

Several features need the same three additions. Add them once, in document 1 and document 2.

- An App Group, `group.dev.aquilon.fitnesstimer` (new), for state shared with extensions. Document 1 deferred it: the store uses `UserDefaults.standard` until the first extension needs shared data.
- A widget extension target in `FitnessTimer.xcodeproj/project.pbxproj` (new) for Live Activities, controls and widgets.
- App Intents in the app target, which also means removing `LM_SKIP_METADATA_EXTRACTION = YES` from `FitnessTimer.xcodeproj/project.pbxproj`.
