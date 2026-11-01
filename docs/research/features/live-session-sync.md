# Live session sync between iPhone and Apple Watch

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Needs product decision | iPhone, Apple Watch | Large | [HealthKit workout session](healthkit-workout-session.md) | Changes "no phone/watch sync" and "no HealthKit session or extended runtime" |

## Executive summary

Live session sync would show one running workout on both your iPhone and your Apple Watch at the same time. You start an EMOM on the watch; the phone on the floor shows the same big clock. You pause on the phone; the watch pauses too.

The problem: a coach wants the class clock on the phone or the TV but control on the wrist, and an athlete wants the watch for haptics and the phone for big digits. Today each device runs its own independent workout. One device cannot see or control the other.

Recommendation: **needs a product decision**; our engineering advice is **not now**. Apple's supported way to do this is HealthKit workout mirroring, which needs a HealthKit workout session on the watch, Health permission, and a saved workout in the Health app. AGENTS.md states that the watch requests no HealthKit session and that there is no phone/watch sync, so this feature changes two product promises. The effort is large, and it depends on [HealthKit workout session](healthkit-workout-session.md) shipping first.

The largest risks are timing and reliability. The two devices have separate clocks, so a naive design shows two different times and plays the 3-2-1 beeps twice, a little out of step. Apple's own mirroring has a reported failure on iOS and watchOS 26 that Apple says it is still working on. A coach who loses the clock in the middle of a class will not trust the app again.

## Design guidance

This is concept guidance for a decision. Nothing is built.

- **Where it appears.** No new button. When the watch starts a workout and the phone app can receive it, the phone switches from setup to the running screen of the same workout. A small label above the clock says "Running on Apple Watch."
- **Leader and follower.**
  - The watch leads: it owns the workout, the clock and the cues.
  - The phone follows: it shows the same phase, time and round, and its controls send Pause, Resume and Reset to the watch.
  - Only the leader plays the 3-2-1 beeps and phase tones. The follower is silent, so the athlete never hears two beeps out of step.
- **States.**
  - Before start: each device shows its own setup, as today.
  - Running: both show the same phase colour (orange `#FF6B1A` work, blue `#4DA3FF` rest) and the same time to the second.
  - Paused: both show Paused; either device can Resume.
  - Finished: both show the completion screen; Reset on either device returns both to setup.
  - Connection lost: the watch continues. The phone keeps the last phase on screen, dims the clock, and shows "Lost connection to Apple Watch." Do not let the phone guess the time.
  - Health permission denied or unavailable: no mirroring; each device runs on its own, as today. No alert during a workout.
- **Copy.** Draft translations; a reviewer must check each one before it ships.

  | English | de | es | fr | it | ja | ko | pt-BR | ru | zh-Hans | zh-Hant |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | Running on Apple Watch | Läuft auf der Apple Watch | En curso en el Apple Watch | En cours sur l’Apple Watch | In corso su Apple Watch | Apple Watchで実行中 | Apple Watch에서 실행 중 | Em andamento no Apple Watch | Идёт на Apple Watch | 正在 Apple Watch 上运行 | 正在 Apple Watch 上執行 |
  | Lost connection to Apple Watch | Verbindung zur Apple Watch getrennt | Se perdió la conexión con el Apple Watch | Connexion à l’Apple Watch perdue | Connessione con Apple Watch persa | Apple Watchとの接続が切れました | Apple Watch와의 연결이 끊겼습니다 | Conexão com o Apple Watch perdida | Связь с Apple Watch потеряна | 与 Apple Watch 的连接已断开 | 與 Apple Watch 的連線已中斷 |

- **Visual language.** The phone running screen does not change: near-black `#0B0B0C` or the phase colour, chalk `#F4F2EE` ink, Barlow Condensed digits, large controls. The status label uses Barlow at body size with the secondary grey `#A3A09A`.
- **Accessibility.** VoiceOver on the follower reads "Running on Apple Watch" once, when mirroring starts. Phase changes are announced by the leader only (see [VoiceOver announcements](voiceover-announcements.md)). The connection-lost state is written in text, not shown by dimming alone.
- **iPhone, iPad and Apple Watch.** iPhone and Apple Watch only. iPad cannot pair with a watch. The [external display](external-display.md) view on a TV would follow the phone.
- **What not to do.**
  - Do not play cues on both devices.
  - Do not show a time on the follower that the leader did not send.
  - Do not ask for Health permission in the middle of a workout.
  - Do not describe this in marketing until it ships.
- **Human Interface Guidelines.** [Workouts](https://developer.apple.com/design/human-interface-guidelines/workouts): "Provide workout controls that are easy to find and tap," and "provide clear feedback that indicates when a session starts or stops."

## Background

### What this feature enables

- **Coach with a wrist remote.** Mia coaches a 6 a.m. class. Her phone shows the clock on the gym TV. She starts and pauses the workout from her watch while she walks between athletes.
- **Big digits and haptics.** Noah does an AMRAP. He wants haptic taps on his wrist and the big clock on the phone leaning against the wall. Both show the same time.
- **Start on the wrist, check on the phone.** Omar starts Intervals on his watch on the track, then sets the phone on the bench to see the round count at a glance.

**How the Apple technology works.** *HealthKit workout mirroring* lets a watch app that runs a HealthKit workout session mirror that session to its iPhone app. The watch calls a start-mirroring method; if the iPhone app is not running, the system launches it in the background. Apple's WWDC23 session says HealthKit "gives my app 10 seconds to start a live activity and call a handler to start mirroring." Then both sides send data to each other, and pausing or resuming on either device changes both. The session requires HealthKit permission, and it records a workout to Health (see [HealthKit workout session](healthkit-workout-session.md)). The other transport is *WatchConnectivity* (see [preset sync](preset-sync.md)); its immediate messages need the other app to be reachable, which on the watch means in the foreground.

### How other apps do it

- **Apple sample "Build a multi-device workout app" (WWDC23 session 10023).** The watch starts the session and mirrors it to the iPhone. Pausing on the watch pauses the iPhone's mirrored session, and resuming on the iPhone notifies the watch. The watch sends cycling metrics to the iPhone; the iPhone sends water intake back. What to copy: the watch as leader, both devices with controls. What to note: it depends on a HealthKit workout session.
- **Gentler Streak.** BGR (January 19, 2023) reports that Gentler Streak's mirror tracking and Live Activity bring Apple Watch workout tracking to the iPhone, useful "for all workouts where you can place your iPhone in a visible spot and monitor mid-workout progress." What works: the phone as a second, bigger screen. What to note: it is a Health-based workout app, not a timer.
- **SmartWOD Timer.** Version 1.44.1 notes say "You can now start a workout directly from your Apple Watch — no phone needed." A user review says "Nothing syncs with my phone unless it's controlled by my phone to start with." Lesson: if the devices do not share a session, say so clearly; users notice.
- **Seconds Pro Interval Timer.** The listing says "Seconds Pro runs on the watch by itself, so the phone can stay in the locker." The listing does not describe live control of a phone workout from the watch. Lesson: a strong watch-alone experience may be enough for most athletes.
- **Reported failure.** An Apple Developer Forums thread ("watchOS 26.0.2 / iOS 26.0.1 + Workout Session Mirroring Failure") reports mirrored sessions that disconnect, data that fails to send, and a reproduction with Apple's sample. Apple DTS suggests starting mirroring only after the session is prepared or running, and in November 2025 said the report duplicates an issue the HealthKit team is working on.

**Lessons for FIT TMR**

- One device must lead time and cues. Apple's design makes the watch the leader.
- The real cost is HealthKit: permission, a recorded workout and a changed product promise.
- Mirroring has a known failure on version 26; any design must fall back to two independent sessions with no data loss.
- A good watch-alone experience plus [preset sync](preset-sync.md) solves much of the same need at lower cost.

### Why we would do it

- People want one workout visible on the wrist and on the phone or TV.
- A coach gets a wrist remote for the class clock.
- If [HealthKit workout session](healthkit-workout-session.md) ships, mirroring reuses that session.

### Why we might not

- Each device derives time from its own `ContinuousClock` through `TimerClock`. The two clocks have different origins and no shared reference. A naive sync sends an elapsed value that is already stale on arrival.
- Both devices would play the 3-2-1 beeps and transition tones. Cue duplication needs a leader/follower rule, which the current `TimerSession` does not have.
- WatchConnectivity `sendMessage` needs the counterpart to be reachable; on the watch that means the watch app is in the foreground. Background delivery methods are not timely enough for a 50 ms update loop.
- HealthKit mirroring requires a HealthKit workout session on the watch and HealthKit authorization. AGENTS.md states the watch requests no HealthKit session.
- Mirroring has a reported, open failure on iOS and watchOS 26.

### How it fits FIT TMR today

- Each device runs its own `TimerSession` (`FitnessTimer/Timing/TimerSession.swift`). It derives time from `ContinuousTimerClock` through the `TimerClock` protocol (`FitnessTimer/Timing/TimerDependencies.swift`), which waits 50 ms between updates.
- Both devices play their own cues and haptics.
- The watch requests no HealthKit session; AGENTS.md states this. No sync code exists, and no code imports HealthKit or WatchConnectivity.

## Technical plan

Not planned. If the product decision changes:

1. Ship [HealthKit workout session](healthkit-workout-session.md) on the watch first.
2. Decide the leader/follower rule for time and cues. Proposal: the watch leads; the phone is silent.
3. Model the follower as a `TimerSession` that takes snapshots from the leader instead of a local clock. RED: a `FitnessTimerTests` case where a follower given a leader snapshot (phase, elapsed at a leader timestamp) shows the same phase and plays no cue. GREEN: add the follower input behind an injected interface.
4. Start from Apple's WWDC23 multi-device workout sample for the mirroring calls. Start mirroring only after the session is prepared or running (DTS advice in the forum thread).
5. Verify only on paired physical devices; record results honestly. Simulators cannot prove mirroring timing.

When to revisit: after HealthKit workout session ships, and after Apple resolves the reported version 26 mirroring failure.

## Research

### Platform availability

- HealthKit mirroring: `startMirroringToCompanionDevice(completion:)` on watchOS 10+; the iPhone app receives the session through the HealthKit store's `workoutSessionMirroringStartHandler` (iOS 17+). If the iPhone app is not running, the system launches it in the background. The method fails on a session that has ended.
- Data flows both ways with `sendData(toRemoteWorkoutSession:completion:)`. The phone can pause and resume. `stopMirroringToCompanionDevice(completion:)` stops mirroring; the mirrored session's delegate then gets a disconnect with an error.
- WatchConnectivity `sendMessage(_:replyHandler:errorHandler:)`: needs `isReachable == true`.

### Entitlements, capabilities and Info.plist keys

- HealthKit mirroring: HealthKit capability and `NSHealthShareUsageDescription` / `NSHealthUpdateUsageDescription`. See [HealthKit workout session](healthkit-workout-session.md).

### App Review and policy notes

- Guidelines 2.5.1 and 5.1.3 apply through HealthKit.
- Marketing text must not describe session sync until it ships.

### Open questions

- Which device leads the cues? Proposal: the watch.
- Should the phone be able to start a mirrored workout, or only follow one? Not researched.
- Is a watch-alone experience plus [preset sync](preset-sync.md) enough for most athletes?

### Sources

Read on 2026-10-31:

- [Build a multi-device workout app, WWDC23 session 10023 transcript](https://nonstrict.eu/wwdcindex/wwdc2023/10023/)
- [startMirroringToCompanionDevice(completion:), Apple Developer Documentation](https://developer.apple.com/documentation/healthkit/hkworkoutsession/startmirroringtocompaniondevice(completion:))
- [Apple Developer Forums, workout session mirroring failure on watchOS 26.0.2](https://developer.apple.com/forums/thread/804276)
- [WCSession (Apple)](https://developer.apple.com/documentation/watchconnectivity/wcsession)
- [Workouts, Human Interface Guidelines (Apple)](https://developer.apple.com/design/human-interface-guidelines/workouts)
- [Gentler Streak adds Live Activity support, in-app mirror tracking (BGR)](https://bgr.com/tech/gentler-streak-adds-live-activity-support-in-app-mirror-tracking/)
- [SmartWOD Timer, App Store listing](https://apps.apple.com/us/app/smartwod-timer-wod-timer/id1248966041)
- [Seconds Pro Interval Timer, App Store listing](https://apps.apple.com/us/app/seconds-pro-interval-timer/id363978811)

Read for the earlier version of this document:

- [stopMirroringToCompanionDevice(completion:), Apple Developer Documentation](https://developer.apple.com/documentation/healthkit/hkworkoutsession/stopmirroringtocompaniondevice(completion:))
- [Introducing Watch Connectivity, WWDC15 session 713 transcript](https://nonstrict.eu/wwdcindex/wwdc2015/713/)
