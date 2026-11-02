# Silent audio keep-alive

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Set aside: silence alone kept the app running on the iPhone, but iOS refused Live Activity updates ("only playing background media"). Silence now fills only the gaps between cues during the HealthKit workout session (see [Live Activities](live-activities.md)) | Do not do alone | iPhone, iPad | Small | — | Changes "no background alerts" |

## Executive summary

The idea: FIT TMR plays a silent sound when the phone locks, so iOS keeps the app running. The 3-2-1 beeps and phase tones then keep playing with the phone in a pocket or on the floor.

The problem is real. A lifter locks the phone between sets, or a CrossFit athlete switches to the music app mid-EMOM. Before the HealthKit workout session, FIT TMR stopped all cues when it left the screen. Today a running iPhone workout keeps its cues while locked.

The recommendation is **do not do, at any time**. Apple allows the background audio mode only for audio that a person can hear. Developers report App Review rejections when the reviewer cannot hear background audio. A silent track is the exact pattern that the rule targets. The work is small, but the risk is a rejected update, and the fix would be to remove the feature again.

The correct paths already have their own documents. [Background cues](background-cues.md) sounds each boundary with scheduled local notifications. [AlarmKit](alarmkit.md) sounds the rest end and the workout end through Silent mode. [Live Activities](live-activities.md) keeps the clock visible on the Lock Screen. [Spoken cues](spoken-cues.md) could one day be real audible content that justifies the audio mode, but that is a separate product decision.

The largest cost is App Review risk. A second cost is battery: a keep-alive runs the app and the audio hardware for the whole workout.

## Design guidance

This feature is set aside. Do not design a "keep running in background" switch. If the gym problem is reopened, design it through [background cues](background-cues.md) or [AlarmKit](alarmkit.md). The points below say what any background sound design must get right.

- **What the app does today.** On iPhone, a running workout keeps going while the phone is locked. An HealthKit workout session that saves nothing keeps the app running, the cues play, and silence fills the gaps between them. The screen stays awake while a workout runs in the foreground.
- **States to design for any background path.** Before start: tell the athlete that cues stop when the phone locks, or that they continue, in one short line. Running in background: the athlete hears cues or sees a Lock Screen clock. Paused: no background sound. Finished: one clear end signal. Denied: if the athlete refuses notification or alarm permission, say what still works ("Keep FIT TMR open to hear cues").
- **Copy.** Short, verb first, in the athlete's words: "Keep the screen on to hear every beep." Never promise background sound that the system can suppress. All text goes through the String Catalog in all 11 languages.
- **Music.** FIT TMR beeps mix with the athlete's music. Any background design must keep that. Do not take the Now Playing slot or stop the athlete's music.
- **Silent mode.** The Ring/Silent switch mutes notification sounds. Only AlarmKit breaks through. Say this in the copy for the notification path.
- **Visual language.** Near-black background `#0B0B0C`, chalk text `#F4F2EE`, orange work `#FF6B1A`, blue rest `#4DA3FF`, Barlow and Barlow Condensed digits, large controls for a sweaty hand.
- **Accessibility.** VoiceOver must read any background-sound explanation. Do not put information in colour or sound alone; haptics and the on-screen clock carry the same phase change.
- **iPhone, iPad and Apple Watch.** iPhone is the main case. iPad has no haptics on most models. The watch has its own rules (see [watch extended runtime](watch-extended-runtime.md) and [HealthKit workout session](healthkit-workout-session.md)).
- **What not to do.** Do not play silence, near-silence or a looped tone to keep the app alive. Do not hide a keep-alive behind a setting.
- **Human Interface Guidelines:** [Playing audio](https://developer.apple.com/design/human-interface-guidelines/playing-audio).

## Background

### What this feature enables

- A lifter starts a 3-minute rest, locks the phone and walks to the chalk bucket. With a keep-alive, the rest-end tone plays in the locked phone.
- A CrossFit athlete runs a 20-minute EMOM and opens the music app to skip a song. With a keep-alive, the next 3-2-1 plays while the music app is in front.
- A runner on a treadmill keeps the phone in a cup holder with the screen off to save battery. With a keep-alive, each interval change still beeps.

**The Apple technology in plain words.** iOS *suspends* an app shortly after it leaves the screen. A suspended app runs no code, so its timers stop. A *background mode* lets an app keep running for one declared purpose. The `audio` background mode is for apps that play audible content, such as music or audiobooks. The app declares it in its Info.plist under `UIBackgroundModes`. While the audio session plays, iOS does not suspend the app. A "silent audio keep-alive" declares that mode and plays a silent track only to stop suspension. App Review Guideline 2.5.4 says background services may be used only for their intended purposes.

### How other apps do it

**Seconds Interval Timer (Runloop).** The App Store listing says: "The timer keeps going in the background while you use other apps or the screen sleeps." It also plays the person's own music "per timer or per interval", and cues "duck the music and it comes back up when they are done". The listing does not say which system mechanism it uses.
- What works: background running comes with real audible content (music and spoken interval names).
- Copy: if FIT TMR ever runs in the background, real audible content such as [spoken cues](spoken-cues.md) must be the reason.
- Avoid: copying the claim without the content behind it.

**Periodic Timer.** The listing says the app "Works in the background", and its FAQ answers "Why the timer doesn't work in the background?" with "You should allow notifications." It also offers "Prevent Lockscreen" and "Vibration, if sound is off".
- What works: background alerts come from notifications, and the app tells people to allow them.
- Copy: the permission explanation, and the "keep the screen on" option that FIT TMR already has.
- Avoid: an FAQ is the only place that explains the permission. Put it in the setup flow instead.

**Nava Aura (Apple Developer Forums thread 826849).** A reader app with real text-to-speech was rejected three times under Guideline 2.5.4. The most recent rejection says the audio "does not play in the background as intended." The developer added an onboarding flow, review notes and a screen recording. A commenter with a fitness app reports two rejections before approval, and credits a screen recording that showed audio during a session.
- What works: a screen recording in the review notes.
- Lesson: even real audio needs proof. Silent audio has nothing to prove.

**BiznessApps support article.** It quotes a 2.5.4 rejection: "Your app declares support for audio in the UIBackgroundModes key in your Info.plist, but we were unable to play any audible content when the app was running in the background." Apple's suggested fix is to "provide audible content to the user while the app is in the background or remove the "audio" setting".
- Lesson: the reviewer tests for audible content. A silent track fails that test by design.

**Apple DTS advice on background timers (Apple Developer Forums thread 132078).** An Apple engineer recommends accepting suspension: cancel the timer in the background and recreate it on return, and schedule a local notification when an alert is needed. He warns that continuous background modes "always have significant technical limitations" and that App Review checks them under 2.5.4.
- Copy: this is FIT TMR's current design plus [background cues](background-cues.md).

**Lessons for FIT TMR**

- Background running is accepted when the audio is real and audible. Silence is not.
- Timer apps that work with a locked phone use notifications, alarms or real audio content.
- FIT TMR already reconciles the clock on return, so a keep-alive adds only sound, and notifications or AlarmKit give that sound without a keep-alive.

### Why we would do it

- Every cue would play with the phone locked or in another app.
- The engineering change is small.
- No notification permission prompt.

### Why we might not

These are the reasons the feature was set aside.

- App Review Guideline 2.5.4 allows background services only for their intended purposes. Reviewers reject the `audio` mode when they cannot hear audible background content.
- A silent track runs the app and the audio hardware for the whole workout. That uses battery for no audible output.
- An always-active audio session can change how other apps' audio behaves, for example ducking and interruption handling. This is not tested for FIT TMR.
- The current design does not need background execution. `TimerSession` derives elapsed time from the clock and reconciles on return, so the display is correct without a keep-alive.
- Honest paths exist: local notifications ([background cues](background-cues.md)), system alarms ([AlarmKit](alarmkit.md)) and a Lock Screen clock ([Live Activities](live-activities.md)).

### How it fits FIT TMR today

- `FitnessTimer/App/FitnessTimerApp.swift` calls `session.setForeground(phase == .active)` on every scene phase change.
- `FitnessTimer/Timing/TimerSession.swift`: `setForeground(false)` cancels the update loop. `setForeground(true)` reconciles elapsed time without cues and restarts updates.
- `FitnessTimer/Services/AudioCuePlayer.swift` sets the `.playback` category with `.mixWithOthers`, activates the session only to play cues, and deactivates it with `.notifyOthersOnDeactivation`.
- `Configuration/FitnessTimer-Info.plist` declares no `UIBackgroundModes`.
- `FitnessTimerUITests/ForegroundTests.swift` checks that the running clock resumes after a return from the Home Screen.

## Technical plan

Do not build this. The plan below records what it would take, so that nobody re-estimates it.

- `Configuration/FitnessTimer-Info.plist`: add `UIBackgroundModes` with `audio`.
- `FitnessTimer/Services/AudioCuePlayer.swift`: keep the audio session active for the whole running workout and loop a silent asset. This conflicts with the current activate-play-deactivate order and with the AGENTS.md rule that the session is released after reset.
- `FitnessTimer/Timing/TimerSession.swift`: keep the update loop running when `isForeground` is false.
- Tests: a `TimerSessionTests` case that checks cues still fire with `setForeground(false)`. The App Review outcome cannot be tested.

**When to revisit.** Do not. If background cues are approved as a product change, build them with notifications ([background cues](background-cues.md)), system alarms ([AlarmKit](alarmkit.md)) or real audible content such as [spoken cues](spoken-cues.md), never with silence.

## Research

### Platform availability

- The `audio` background mode exists on iOS and iPadOS. On watchOS, background audio is a separate path (see [watch extended runtime](watch-extended-runtime.md)).

### Entitlements, capabilities and Info.plist keys

- `UIBackgroundModes` → `audio` in `Configuration/FitnessTimer-Info.plist`. No entitlement.

### App Review and policy notes

- Guideline 2.5.4: "Multitasking apps may only use background services for their intended purposes: VoIP, audio playback, location, task completion, local notifications, etc."
- A quoted rejection says the reviewer was "unable to play any audible content when the app was running in the background".
- Forum thread 826849 shows repeated 2.5.4 rejections even for an app with real speech audio.

### Open questions

- None for this feature. Questions about background sound belong to [background cues](background-cues.md) and [AlarmKit](alarmkit.md).

### Sources

- [App Review Guidelines, Apple Developer](https://developer.apple.com/app-store/review/guidelines/)
- [Apple Developer Forums, repeated rejection under Guideline 2.5.4](https://developer.apple.com/forums/thread/826849)
- [Apple Developer Forums, app timer in the background](https://developer.apple.com/forums/thread/132078)
- [BiznessApps, App Rejection from Apple on Guideline 2.5.4 for audio playback](https://www.biznessapps.com/support-sub/hc/en-us/articles/360015551979-App-Rejection-from-Apple-on-Guideline-2-5-4-for-audio-playback-)
- [Seconds Interval Timer on the App Store](https://apps.apple.com/app/475816966)
- [Periodic Timer on the App Store](https://apps.apple.com/us/app/periodic-timer/id933241656)
- [Playing audio, Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/playing-audio)
