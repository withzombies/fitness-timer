# tvOS app

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Set aside | Do not do | Apple TV | Large | [External display](external-display.md) | Adds a platform beyond iPhone, iPad and Apple Watch |

## Executive summary

A native Apple TV app would put the FIT TMR clock on the gym TV with no phone in the loop. You pick the workout with the Siri Remote and press Play.

The need is real in group settings: a CrossFit box, a garage gym or a class wants one clock that the whole room can read. A personal timer does not need it. Several interval timers already sell Apple TV versions.

We recommend that we do not build it. FIT TMR already covers the gym TV. On iOS 27 and later, the iPhone sends a full-screen timer with no controls to a TV through AirPlay screen mirroring or a cable, and the phone stays the remote. A tvOS app adds a whole platform: new screens built for the Siri Remote and the focus engine, a new target, a new scheme and a new test run. The timer logic would port, but every screen would be new. The effort is large.

The largest cost is upkeep. Every future feature must then work, and be tested, on four platforms instead of three.

We reopen this only if users report the TV timer from the phone as inadequate, or if gym owners become a target group.

## Design guidance

If this feature is reopened, a design must get these points right:

- **Distance first.** People read the TV from about 8 feet (2.5 m) or more. The digits, phase colour and round must be readable across a room. Start from the existing TV timer layout on the phone's external display: full screen, no controls, a 5% margin for TV overscan.
- **Entry point.** The app opens on mode selection. The athlete moves with the Siri Remote swipe surface and the focus engine highlights the current choice. Steppers must work with up/down swipes and clicks.
- **States.** Ready, 3-2-1 lead-in, running (work in orange `#FF6B1A`, rest in blue `#4DA3FF`), paused, and finished. The Play/Pause button pauses and resumes. The Back (Menu) button asks before it ends a running workout.
- **Visual language.** Near-black background (`#0B0B0C`), chalk text (`#F4F2EE`), Barlow for text and Barlow Condensed for digits. Keep the phone's layout so athletes recognise it.
- **Sound.** Cues play through the TV. Let the athlete turn sound off. There are no haptics on Apple TV.
- **Screen saver.** Keep the TV awake while a workout runs, as the phone does.
- **Accessibility.** VoiceOver on tvOS reads focused items. Do not show phase in colour alone; show the phase name. Respect Reduce Motion for focus effects. Support Bold Text and larger text where tvOS offers it.
- **Copy.** Short and verb first. All text goes through the String Catalog in all 11 languages.
- **What not to do.** Do not imply that the TV and the phone or watch share a session. They would not. Do not ask the athlete to type numbers with the on-screen keyboard; use steppers.
- **HIG.** [Designing for tvOS](https://developer.apple.com/design/human-interface-guidelines/designing-for-tvos).

What the current app does instead: on iOS 27 and later, the athlete opens Control Center, chooses Screen Mirroring and picks an Apple TV or AirPlay TV, or connects a cable. The TV shows a full-screen timer with no controls. The phone stays the remote and must stay unlocked. On iOS 26 the TV mirrors the phone screen as it is.

## Background

### What this feature enables

- A CrossFit coach runs a class EMOM. The box TV shows the clock for 12 athletes. The coach uses the Siri Remote and keeps the phone in a pocket.
- A garage-gym athlete starts Intervals on the living-room Apple TV and trains without a phone nearby.
- A small studio leaves the Apple TV on the timer all day, with no staff phone tied to it.

How the Apple technology works, in plain words. tvOS is the system on Apple TV. A tvOS app is a separate app target in the same project; it can share code with the iPhone app. Apple TV has no touch screen. People move a highlight between items with the Siri Remote; Apple calls this the *focus engine*. The remote also has Play/Pause and Back buttons. Some TVs cut off the screen edges (*overscan*), so content needs a margin.

### How other apps do it

- **HIIT-Counter** ([App Store](https://apps.apple.com/app/hiit-counter/id1288925021)). An Apple TV-only interval timer. The athlete sets work and rest with the Siri Remote; Play/Pause pauses and resumes, and Menu ends the workout early. It shows a large colour-coded ring (green for work, red for rest), beeps over the last five seconds, plays optional spoken cues over music, and keeps the screen saver off during workouts. *Copy:* map Play/Pause to pause and keep the screen awake. *Avoid:* phase shown in colour alone.
- **Interval Timer · HIIT & Yoga** ([App Store](https://apps.apple.com/us/app/id6771439087)). One purchase covers iPhone, iPad, Apple Watch and a native Apple TV app ("driven by the Siri Remote", tvOS 26.4 or later). It also offers AirPlay casting to a TV for a "full-screen workout dashboard". *What works:* it offers both paths. *Lesson:* even an app with a native TV app still offers casting from the phone, the path FIT TMR already has.
- **Workout Timer - HIIT and WOD** ([App Store](https://apps.apple.com/us/app/id1092892833)). An Apple TV-only timer with Tabata, rounds and an interval stopwatch. Its last update (version 1.1) is dated 01/07/2019. *Lesson:* a separate TV-only app is easy to leave unmaintained.
- **SmartWOD Timer** ([App Store](https://apps.apple.com/us/app/smartwod-timer-wod-clock/id1248966041)). A CrossFit timer (AMRAP, EMOM, For Time, Tabata) with no Apple TV app. It casts the timer to a TV with Chromecast, and its release notes let the athlete choose where sound plays: TV or phone. *Copy:* let the athlete choose where cues play. *What works:* a big-screen path with no TV app.

Lessons for FIT TMR:

- The phone-as-remote path is common, even among apps that also ship a TV app.
- Native TV apps add Siri Remote control and screen-saver handling. Both are small, but they are more screens to build and test.
- Where sound plays matters on a TV. FIT TMR has not yet confirmed on a device that cues play on the TV.

### Why we would do it

- The TV works with no phone. The athlete does not have to keep a phone unlocked during the workout.
- A gym can leave the timer on the TV all day.
- The domain and timing code already compile outside the iPhone app, so the timer logic would port.

### Why we might not

These are the reasons the feature was set aside.

- A tvOS target is a new platform in `FitnessTimer.xcodeproj/project.pbxproj`, new UI for the focus engine and Siri Remote, a new scheme and a new test matrix in `Scripts/verify.sh`.
- The domain and timing code port cleanly, but every view in `FitnessTimer/Features/` is touch first.
- The external display feature already puts a full-screen timer on a TV on iOS 27 and later, through AirPlay screen mirroring or a cable. The phone stays the remote. This covers the gym-TV case without a tvOS target.
- The current product constraints name iPhone, iPad and Apple Watch only.
- Gym televisions are a class-business need, not a personal-timer need.
- A tvOS session would be a third independent session. The product does not sync sessions between devices.

### How it fits FIT TMR today

- `FitnessTimer/Features/ExternalTimerView.swift` shows the TV timer: ready, lead-in, running, paused and finished stages, no controls, text scaled to the screen height and a 5% overscan margin.
- `FitnessTimer/Features/TimerRootView.swift` registers it as a non-interactive scene accessory on iOS 27 and later.
- `Configuration/FitnessTimer-Info.plist` sets multiple scenes to on for the external display.
- `Package.swift` compiles `FitnessTimer/Domain`, `FitnessTimer/Persistence` and `FitnessTimer/Timing` for macOS as a portable test harness. This shows the timer logic does not depend on iPhone UI code.
- `FitnessTimer/Timing/TimerEngine.swift` and `FitnessTimer/Timing/TimerSession.swift` hold the timer logic that a TV app would reuse.
- The project has no tvOS target.

## Technical plan

What it would take:

1. Review the TV timer on real TVs first: Apple TV over AirPlay and a cable. Close the open device checks in [External display](external-display.md), including whether the cues play on the TV.
2. Add a tvOS app target to `FitnessTimer.xcodeproj/project.pbxproj` and a shared scheme. Share `FitnessTimer/Domain`, `FitnessTimer/Persistence`, `FitnessTimer/Timing`, `FitnessTimer/Resources/Sounds` and `FitnessTimer/Resources/Localizable.xcstrings` through target membership. Keep the same signing team and a new bundle ID under `dev.aquilon.fitnesstimer`.
3. Add tvOS adapters (new): audio cue player with the same mixing session, screen-awake control, and a no-op haptics player.
4. Build tvOS views (new): mode selection and steppers for the focus engine, and a running screen that reuses the presentation of `ExternalTimerView`. Map Play/Pause to pause and resume; Back asks before it resets.
5. Add a tvOS run to `Scripts/verify.sh` and a test plan in `TestPlans/`. Never skip it when the runtime is missing.
6. Add tvOS previews; preview adapters must not play audio or change idle state.

RED–GREEN–REFACTOR:

- RED: a test that a Play/Pause command on a running session pauses it and a second one resumes it. GREEN: add the command mapping. REFACTOR: share it with any future remote control path.
- RED: UI tests that find each tvOS control by accessibility identifier and move focus through setup. GREEN: build the views.
- RED: language layout tests for German, Russian and Japanese on a 1920 × 1080 screen. GREEN: fix layout.

Verification: `Scripts/verify.sh` with the new tvOS destination; a device check on an Apple TV for sound, screen saver and overscan.

When to revisit: if users report the phone-to-TV timer as inadequate, or if a gym-owner segment becomes a goal. Start with a landscape-only iPad layout review and a tvOS spike that reuses `TimerEngine` and `TimerSession`.

## Research

### Platform availability

- tvOS apps are a separate target and SDK. The app would need its own minimum tvOS version; not decided.
- The phone-to-TV path (`ExternalTimerView` through a scene accessory) needs iOS 27 or later. iOS 26 mirrors the phone screen.
- One comparable native TV timer requires tvOS 26.4 or later; another requires tvOS 26.0.

### Entitlements, capabilities and Info.plist keys

- A tvOS target needs its own Info.plist in `Configuration/`, its own app icon and, as far as we know, a layered icon and top shelf image (not checked against Apple documentation in this research). These would be new design assets beside `Design/Icons/`.
- No entitlement is expected for a timer.

### App Review and policy notes

- No timer-specific guideline applies. The app must be fully usable with the Siri Remote.
- Universal purchase (one App Store record for iPhone and TV) is possible; not decided.

### Open questions

- Do the cue sounds play on the TV through the current phone-to-TV path? Not yet confirmed on a device (README).
- Would a TV app need its own presets, or none? The product has no preset sync.
- Is a gym-owner segment a product goal? Not decided.

### Sources

- [Designing for tvOS, Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/designing-for-tvos)
- [HIIT-Counter on the App Store (tvOS)](https://apps.apple.com/app/hiit-counter/id1288925021)
- [Interval Timer · HIIT & Yoga on the App Store (tvOS)](https://apps.apple.com/us/app/id6771439087)
- [Workout Timer - HIIT and WOD on the App Store (tvOS)](https://apps.apple.com/us/app/id1092892833)
- [SmartWOD Timer - WOD Clock on the App Store](https://apps.apple.com/us/app/smartwod-timer-wod-clock/id1248966041)
