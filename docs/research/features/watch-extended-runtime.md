# Watch extended runtime session

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Set aside | Not now | Apple Watch | Small | — | Changes "no HealthKit session or extended runtime" |

## Executive summary

The idea: FIT TMR on Apple Watch keeps counting and beeping after the athlete lowers the wrist. Apple calls the tool for this an *extended runtime session*. It is meant for short self-care, mindfulness, physical therapy and smart-alarm tasks.

The gym problem is real. An athlete runs an EMOM on the watch, drops the wrist to pick up a kettlebell, and watchOS can move FIT TMR out of the way. The cues stop until the wrist comes up. Time is correct on return, but beeps are lost.

The recommendation is **not now**. Apple states that these sessions are for activities that are not workouts, and that a strenuous activity should use a workout session. The session types also do not fit: self care stops at 10 minutes, and mindfulness misdescribes a workout timer. AGENTS.md says the watch requests no extended runtime. The correct keep-alive for a workout is a HealthKit workout session, which is its own product decision in [HealthKit workout session](healthkit-workout-session.md). The work would be small, but it would use the wrong tool.

The largest risk is a misuse of the session type. Apple tells developers to select the type from the app's intended use, not from the features it gives. A second risk is that the system can end the session early for time, power or heat.

Reopen this only if FIT TMR adds a short non-workout mode, for example a guided breathing or cool-down timer under 10 minutes.

## Design guidance

This feature is set aside. The points below say what a design must get right if it is reopened for a non-workout mode, and what the watch does today.

- **What the watch does today.** The watch runs its own session in the foreground only. watchOS controls display sleep. When the athlete raises the wrist again, the clock is reconciled silently. The app requests no HealthKit session and no extended runtime.
- **Where it would appear.** Only in a new non-workout mode, such as "Breathe" or "Cool down". Never in EMOM, AMRAP, Intervals or Rest. Rest is still part of a lifting session.
- **States.** Before start: show the session length and that it stays under the limit. Running: the clock runs with the wrist down and haptics mark each phase. Paused: end the session; resume starts a new one. Finished: one clear haptic and a summary. Unavailable or ended by the system (time limit, low power, heat): show "Session ended early" and the correct elapsed time.
- **Limits in the UI.** Self care ends at 10 minutes. Mindfulness ends at 1 hour. Do not let setup choose a longer time for that mode.
- **Leaving the app.** Self-care and mindfulness sessions end when the person presses the Digital Crown or opens another app. Say so in one short line.
- **Copy.** Short, verb first, in the athlete's words: "Lower your wrist. FIT TMR keeps time." All text goes through the String Catalog in all 11 languages.
- **Visual language.** Near-black background `#0B0B0C`, chalk text `#F4F2EE`, orange work `#FF6B1A`, blue rest `#4DA3FF`, Barlow and Barlow Condensed digits, large controls for a sweaty hand. Use a distinct look for an active session so the athlete can see it at a glance.
- **Accessibility.** VoiceOver labels for start, pause and end. Haptics plus text for every phase change, never colour or sound alone. Respect Reduce Motion in the progress ring.
- **iPhone, iPad and Apple Watch.** Watch only. iPhone has no equivalent; see [background cues](background-cues.md) and [AlarmKit](alarmkit.md).
- **What not to do.** Do not use the mindfulness or physical therapy type to keep a workout timer alive. Do not imply phone/watch synchronization.
- **Human Interface Guidelines:** [Workouts](https://developer.apple.com/design/human-interface-guidelines/workouts).

## Background

### What this feature enables

- A CrossFit athlete runs a 12-minute EMOM on the watch and lowers the wrist to do burpees. With a running session, each 3-2-1 haptic and beep still plays.
- A lifter runs a 3-minute rest on the watch and drops the arm to load the bar. With a running session, the rest-end cue still plays.
- An athlete ends a class with a 5-minute breathing cool-down on the watch. This is the only scenario that fits the API.

**The Apple technology in plain words.** Apple Watch normally suspends an app when the person lowers the wrist. A *background session* keeps an app running for a workout, location tracking or audio. An *extended runtime session* is a second tool with fixed types. Each app supports only one type, set in the Background Modes capability. The app must start the session while it is active. During the session the app can play sounds and haptics or talk to a Bluetooth device, even with the screen off. Apple's table:

| Session type | Runtime | Time limit |
| --- | --- | --- |
| Self care | Frontmost | 10 minutes |
| Mindfulness | Frontmost | 1 hour |
| Physical therapy | Background | 1 hour |
| Smart alarm | Background, schedulable up to 36 hours ahead | 30 minutes |

*Frontmost* means the app stays in front with the screen off, until the time limit, until the app ends the session, or until the person presses the Digital Crown or opens another app. *Background* means the session continues after the person leaves the app. The system can also end a session for high CPU use.

### How other apps do it

**Return, a meditation timer (developer blog).** The watch target uses a mindfulness session so a multi-cycle meditation timer keeps counting after the wrist drops. The developer keeps one session manager at app scope, guards against a second session, starts the session on start and ends it on pause, reset and completion. Return caps durations at the one-hour limit. The post lists end reasons to handle: time limit reached, another app took focus, and suppression for low power or heat. It notes that the simulator does not enforce wrist-drop suspension, so only a real device proves the behaviour. It says workouts that need heart-rate data should use a workout session instead.
- What works: session lifetime tied to the timer state; real-device tests.
- Copy: if a breathing mode is ever added, follow this structure.
- Avoid: a session owned by a view.

**HIIT Workouts (App Store).** The watch app "Keeps running wrist-down for the whole session." The listing also names "Live heart rate" and "a workout saved to the Health app".
- What works: a workout session gives wrist-down running, heart rate and a Health record together.
- Lesson: this is the [HealthKit workout session](healthkit-workout-session.md) path, not extended runtime.

**Seconds Interval Timer (App Store).** "Seconds runs on the watch by itself, so the phone can stay in the locker." It says it can "Save workouts and mindful sessions to Health."
- What works: interval workouts are saved as workouts, and calm sessions as mindful sessions. Each activity uses the record type that matches it.
- Copy: the split by purpose, if FIT TMR adds a breathing mode.

**Apple's own example (documentation).** Apple describes a physical therapy app that uses an extended runtime session for range-of-motion work and a workout session for vigorous cross-training, so the gentle work does not change the Move and Exercise rings.
- Lesson: Apple expects one app to use both tools for different activities.

**Apple engineer answer (Apple Developer Forums thread 682429).** "WKExtendedRuntime sessions are intended for specific use cases—Self Care, Mindfulness, Physical Therapy, and Smart Alarms. Each use case has a time limit, and only Physical Therapy and Smart Alarms are background running."
- Lesson: other uses are not supported.

**Lessons for FIT TMR**

- Watch workout timers that run wrist-down use a workout session, not an extended runtime session.
- Extended runtime fits short calm activities. Tie the session to the timer state and cap the duration at the limit.
- Test on a real watch. The simulator does not show wrist-down suspension.

### Why we would do it

- Cues would continue with the wrist down for short sessions.
- No HealthKit permission prompt and no Health data.
- Small change: one adapter and one Info.plist entry.

### Why we might not

These are the reasons the feature was set aside.

- Apple's WWDC19 session states: "This API is for scenarios that are not workouts." For strenuous activity it says to "use a workout API for that activity."
- Apple's documentation says: "Select a session type based on the app's intended use—not based on the features that the session provides."
- Self care stops at 10 minutes. A 20-minute AMRAP does not fit.
- Mindfulness and physical therapy misdescribe a gym timer. Physical therapy runs for 1 hour in the background, but Apple points strenuous activity to a workout session.
- AGENTS.md states that the watch requests no extended runtime and that watchOS controls display sleep.
- The correct keep-alive for a workout is a HealthKit workout session, covered in [HealthKit workout session](healthkit-workout-session.md).

### How it fits FIT TMR today

- `FitnessTimerWatch/FitnessTimerWatchApp.swift` calls `session.setForeground(phase == .active)` on every change of the app's aggregate scene phase. The shared `AudioCuePlayer` stops cue audio on an audio interruption.
- `FitnessTimerWatch/FitnessTimerWatchApp.swift` builds the watch `TimerSession` with `AudioCuePlayer`, `WatchHapticPlayer` and `WatchScreenController`.
- `FitnessTimerWatch/WatchPlatformServices.swift` holds the watch haptic and screen adapters. A session adapter would follow the same pattern.
- `Configuration/FitnessTimerWatch-Info.plist` declares no `WKBackgroundModes`.
- There are no breathing or cool-down modes. `WorkoutMode` has EMOM, AMRAP, Rest and Intervals.

## Technical plan

Do not build this for the current modes. If a non-workout mode is approved, it would take:

- `FitnessTimer/Timing/TimerDependencies.swift`: a small `@MainActor` protocol, for example `RuntimeSessionControlling`, with `start()` and `end()`. The iPhone injects a no-op.
- `FitnessTimerWatch/WatchPlatformServices.swift`: a watch adapter that owns one `WKExtendedRuntimeSession`, sets its delegate, guards against a second session, and reports end reasons.
- `FitnessTimer/Timing/TimerSession.swift`: call `start()` when the non-workout mode starts or resumes, and `end()` on pause, reset and completion.
- `Configuration/FitnessTimerWatch-Info.plist`: `WKBackgroundModes` with the chosen session type (self care or mindfulness).
- The setup range of the new mode must stay under the session limit.

RED–GREEN–REFACTOR:

1. RED: a `TimerSessionTests` case with a fake controller asserts one `start()` on start and one `end()` on pause, reset and completion, and no call for EMOM, AMRAP, Rest or Intervals.
2. GREEN: add the protocol, the calls and the no-op adapter.
3. REFACTOR: add the watch adapter. It has no unit test of the system session; check it on a device.

Verification: a real Apple Watch, wrist down for the full session, then raise the wrist and check the clock. The simulator does not enforce wrist-down suspension.

**When to revisit.** Only if a non-workout mode is added, for example a guided breathing or cool-down timer under 10 minutes. The Rest mode is still part of a lifting session and does not qualify. For wrist-down workouts, see [HealthKit workout session](healthkit-workout-session.md).

## Research

### Platform availability

- `WKExtendedRuntimeSession`: watchOS 6 and later. The WWDC19 session introduced it.

### Entitlements, capabilities and Info.plist keys

- Background Modes capability on the watch target, with one session type. This writes `WKBackgroundModes` to the watch Info.plist.
- Each app supports only one extended runtime session type. It can combine it with other background modes.

### App Review and policy notes

- No App Review rule names this API. Apple's documentation asks developers to choose the type from the app's intended use.
- The system can end a session for sustained high CPU use.
- A smart alarm session must play a haptic during the session. If not, the system warns the person and offers to turn off future sessions.

### Open questions

- Would a breathing or cool-down mode fit FIT TMR's product? That is a product decision, not an engineering question.
- Which end reasons does the system report on watchOS 26 and 27? Not verified on a device.

### Sources

- [Using extended runtime sessions, Apple Developer Documentation](https://developer.apple.com/documentation/watchkit/using-extended-runtime-sessions) (read through the documentation data endpoint)
- [Extended Runtime Sessions, WWDC19 session 251 transcript](https://nonstrict.eu/wwdcindex/wwdc2019/251/)
- [Apple Developer Forums, WatchOS background task without WKExtendedRuntimeSession](https://developer.apple.com/forums/thread/682429)
- [Blake Crosley, watchOS Runtime Is a Contract, Not a Background Task](https://blakecrosley.com/blog/watchos-runtime-contract)
- [HIIT Workouts on the App Store](https://apps.apple.com/app/id6778631886)
- [Seconds Interval Timer on the App Store](https://apps.apple.com/app/475816966)
- [Workouts, Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/workouts)
