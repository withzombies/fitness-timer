# Now Playing and headphone controls

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Set aside | Do not do | iPhone, iPad | Medium | [Background cues](background-cues.md) | Changes "foreground only" and "sounds mix with music" |

## Executive summary

The athlete would squeeze an AirPods stem to pause the workout, and see the FIT TMR clock on the Lock Screen and in Control Center as if it were a song.

The problem is real: during a set, the phone is on the floor and the hands are full or chalky. A pause from the headphones would help a lifter who needs to stop for a moment.

We recommend that we do not build it. The Lock Screen and headphone controls belong to one app at a time, the *Now Playing* app. If FIT TMR takes that slot, the athlete's music app loses it. A stem press then pauses the timer, not the music. FIT TMR plays its beeps on top of the athlete's music on purpose; an app that mixes with other audio cannot normally become the Now Playing app. Lock Screen controls also suggest that the timer runs in the background, and it does not. The effort is medium, but it needs two product changes first: background audio and giving up mix-with-music.

The largest risk is surprise. Apple's guidance says "Avoid repurposing audio controls." An athlete who presses the stem to skip a song and stops the workout instead will blame the app.

We reopen this only if a product decision adds a background audio mode with continuous audible content, such as spoken coaching. Then Now Playing becomes appropriate and the stem-to-pause control follows.

## Design guidance

If this feature is reopened, a design must get these points right:

- **Entry point.** Make it a setting that the athlete turns on, off by default, with one line that says what changes: "Headphone buttons control the timer, not your music."
- **Lock Screen and Control Center.** Show the mode as the title, the phase and round as the subtitle, and the phase time as elapsed and duration. Use FIT TMR artwork: near-black (`#0B0B0C`) with an orange (`#FF6B1A`) or blue (`#4DA3FF`) phase mark and chalk (`#F4F2EE`) digits in Barlow Condensed.
- **States.** Ready: no Now Playing entry. Running: playing, with Pause. Paused: paused, with Play. Finished: remove the entry. Next and Previous: do not show them unless a design gives them a clear meaning; Apple says not to respond to controls the app does not support.
- **Music.** Say clearly that the athlete's music pauses or loses its controls while FIT TMR is Now Playing. Never stop the athlete's music without a visible reason.
- **Headphones removed.** Apple's guidance says people expect playback to pause when they disconnect headphones. Decide if the timer pauses too; it should not silently keep running with no sound.
- **Accessibility.** The Lock Screen entry must have a text title and subtitle that VoiceOver reads. Do not show phase in colour alone.
- **Copy.** Short and verb first. All text goes through the String Catalog in all 11 languages.
- **Devices.** iPhone first. iPad the same. The watch has its own session and is not part of this design.
- **What not to do.** Do not take the Now Playing slot with silence. Do not map a stem press to "next round" or "start rest" without a design review; these are repurposed audio controls.
- **HIG.** [Playing audio](https://developer.apple.com/design/human-interface-guidelines/playing-audio).

What the current app does instead: FIT TMR plays short beeps that mix with the athlete's music. The music app keeps the Lock Screen and headphone controls. The athlete pauses the workout with the large on-screen Pause button. When the phone locks, the cues stop; elapsed time is correct on return.

## Background

### What this feature enables

- A lifter in Rest mode sits on the bench with AirPods in. The rest countdown runs. A stem press would pause the timer for a coach's question.
- An athlete in Intervals has the phone across the room. A glance at the Lock Screen would show the phase and the time left.
- A runner on a treadmill does Intervals and wants to pause from the headphones without touching the phone.

How the Apple technology works, in plain words. iOS shows one *Now Playing* app at a time on the Lock Screen, in Control Center, in the Dynamic Island and in CarPlay. Headphone buttons (play, pause, next, previous) go to that app. Until iOS 27, apps used the Media Player framework for this. iOS 27 adds a new NowPlaying framework (WWDC26 session 312). The app describes what plays (title, subtitle, artwork, time) and which commands it supports, and the system keeps the Lock Screen and other surfaces up to date. A second part of the framework handles media that plays on another device; it uses an app extension and push notifications. An audio session that *mixes with others* plays on top of other apps' audio, such as the Music app.

### How other apps do it

- **Gym Rest Timer** ([App Store](https://apps.apple.com/us/app/id1513430678)). It offers three modes. In Media Player mode the athlete controls and tracks the timer "straight from the lock screen using the media player controls". In Volume Gesture mode, a quick volume down-up press on the phone or a headphone remote restarts the timer. Notification mode sends an alert when rest ends. *What works:* the media-player behaviour is one mode that the athlete chooses, not the default. *Unclear:* the listing does not say what happens to the athlete's music.
- **Lockout: Workout Timer** ([App Store](https://apps.apple.com/kr/app/id6766894725)). It controls Apple Music or Spotify, "whichever you already pay for". Music "ducks for voice cues" and "reacts to interruptions". It shows a Live Activity on the Lock Screen instead of taking over media controls. *Copy:* leave the music app in control and use a Live Activity for the clock.
- **Runkeeper** ([help page](https://help.runkeeper.com/en/hc/the-audio-stat-guide)). Its audio cues use ducking: "the volume of your music will become softer during the audio cue", then it returns to the same level. *What works:* the music app stays in charge; cues sit on top. This is the mix-with-music pattern FIT TMR already uses, with ducking added.
- **A developer on the Apple Developer Forums** ([thread](https://developer.apple.com/forums/thread/44842)) could not make an app the Now Playing app until they removed the mix-with-others option: "your app can't become the 'Now Playing' app if it's explicitly said it wants to run alongside other audio." This is a 2016 report, not Apple documentation, but it matches Apple's description of the option.

Lessons for FIT TMR:

- Fitness apps that respect the athlete's music keep the music app in control and put the clock elsewhere (a Live Activity or the screen).
- When an app does take the media controls, it is an opt-in mode.
- Mixing and Now Playing do not combine. An app must choose.

### Why we would do it

- A hands-free pause from AirPods.
- The clock appears on the Lock Screen, in Control Center and in CarPlay.
- The iOS 27 framework is declarative and keeps the system surfaces up to date from one model.

### Why we might not

These are the reasons the feature was set aside.

- Registering as the Now Playing app takes the Now Playing slot from the athlete's music app. The headphone play/pause command then goes to FIT TMR, not to the music.
- `AudioCuePlayer` uses a playback session that mixes with others on purpose, so beeps sit on top of music. Apple's documentation says that clearing the mix option "interrupts other audio sessions". A public developer report says a mixing app cannot become Now Playing. Becoming Now Playing contradicts this design.
- Apple's guidance: "Avoid repurposing audio controls." and "don't make people stop listening to music from another app if you don't need to."
- Lock Screen transport controls imply that the app runs in the background, which it does not. When the phone locks, the session stops its update loop and cues.
- The remote-session part of the framework adds an app extension and push notifications. FIT TMR would not need it for a local timer, but it shows how large the framework is.
- The iOS 27 framework is new. The app's minimum is iOS 26, so iOS 26 would need the older Media Player path or no feature.

### How it fits FIT TMR today

- `FitnessTimer/Services/AudioCuePlayer.swift` sets the audio session to playback with the mix-with-others option and releases it with "notify others on deactivation". Activation runs off the main actor.
- `FitnessTimer/Services/AudioCuePlayer.swift` observes `AVAudioSession.interruptionNotification`: the cue stops when an interruption begins, and a held session switches on again when it ends or after a media services reset.
- `FitnessTimer/Timing/TimerSession.swift` stops updates in `setForeground(false)` and reconciles time on return. There is no background mode.
- `Configuration/FitnessTimer-Info.plist` declares no `UIBackgroundModes`.
- The app imports no Media Player or NowPlaying framework.
- README: "Sounds mix with music."

## Technical plan

What it would take, after a product decision on background audio:

1. Approve continuous audible content in the background, such as spoken coaching. See [Background cues](background-cues.md) and [Spoken cues](spoken-cues.md). Do not use silence to stay alive; see [Silent audio keep-alive](silent-audio-keep-alive.md).
2. Add the `audio` value to `UIBackgroundModes` in `Configuration/FitnessTimer-Info.plist`.
3. Add a setting (new) in the injected `WorkoutStore`, off by default, for headphone control.
4. When the setting is on, use a non-mixing playback session while a workout runs. Keep activation and deactivation off the main actor, as `AudioCuePlayer` does today.
5. Add a small injected interface (new), for example `NowPlayingPublishing`, with an iOS 27 adapter on the NowPlaying framework (`MediaSessionRepresentable`, `MediaSession`, `MediaCommand`) and an iOS 26 adapter on `MPNowPlayingInfoCenter` and `MPRemoteCommandCenter`, or no iOS 26 support. Previews inject a no-op.
6. Map only Play and Pause to `TimerSession` resume and pause. Publish elapsed phase time from the session snapshot, not from a counter.

RED–GREEN–REFACTOR:

- RED: a `TimerSession` test with a fake publisher asserts that starting publishes a playing state, pausing publishes paused, and reset removes the entry. GREEN: wire the fake.
- RED: a test asserts that a Pause command from the fake pauses the session and Play resumes it, with fake time advanced. GREEN: add the command mapping.
- RED: a test asserts that with the setting off, the app never publishes and keeps the mixing session. GREEN: guard on the setting.

Verification: `Scripts/verify.sh`; a device check with AirPods and with the Music app playing, before and after a stem press; a Lock Screen check. The simulator cannot prove headphone routing; report device results honestly.

When to revisit: if a product decision adds a background audio mode with continuous audible content, Now Playing becomes appropriate and the stem-to-pause control follows.

## Research

### Platform availability

- NowPlaying framework: introduced at WWDC26 and listed in Apple's "What's new in iOS 27" guide. The session page does not state minimum OS versions. The session says the system Now Playing experience is "available on all Apple platforms".
- Main types (session 312): `MediaSessionRepresentable` (id, content, playback snapshot, commands), `MediaSession`, `GenericContent`, `Artwork`, `MediaPlaybackSnapshot`, `MediaCommand` (`.play`, `.pause`, `.previous`, `.next`).
- Remote media sessions use an app extension on the `com.apple.nowplaying` `remote-media` extension point and push notifications.
- A community digest of session 312 says the framework "replaces the old now-playing plumbing" (`MPNowPlayingInfoCenter` and `MPRemoteCommandCenter`). Apple's session page and guide do not say this; not verified.
- `mixWithOthers`: allowed with playback, play-and-record and multi-route categories. "Clearing this option and then activating your session interrupts other audio sessions."

### Entitlements, capabilities and Info.plist keys

- `UIBackgroundModes` with `audio`, only with real audible content.
- No entitlement for a local media session. Remote sessions add an app extension and push notifications.

### App Review and policy notes

- App Review Guideline 2.5.4 limits background modes to their intended purpose (see the linked document for its sources). Background audio without real audible content risks rejection; see [Silent audio keep-alive](silent-audio-keep-alive.md).
- HIG: respond to audio controls only when the app is actively playing audio or is in a clear audio context.

### Open questions

- What is the minimum OS for the NowPlaying framework? Not stated on the pages read.
- Does a mixing session ever get Now Playing on iOS 27? Only a 2016 forum report says no; not verified on iOS 27.
- Should a stem press pause the timer if the athlete removes the headphones? Not decided.

### Sources

- [Meet the Now Playing framework, WWDC26 session 312](https://developer.apple.com/videos/play/wwdc2026/312/)
- [WWDC26 session 312 digest, ivan-magda/wwdc26-notes](https://github.com/ivan-magda/wwdc26-notes/blob/main/sessions/312-now-playing-framework/digest.md)
- [WWDC26 iOS guide, Apple Developer](https://developer.apple.com/wwdc26/guides/ios/)
- [mixWithOthers, Apple Developer Documentation](https://developer.apple.com/documentation/avfaudio/avaudiosession/categoryoptions-swift.struct/mixwithothers)
- [Playing audio, Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/playing-audio)
- [Apple Developer Forums, remote commands with a custom audio app](https://developer.apple.com/forums/thread/44842)
- [Gym Rest Timer on the App Store](https://apps.apple.com/us/app/id1513430678)
- [Lockout: Workout Timer on the App Store](https://apps.apple.com/kr/app/id6766894725)
- [Runkeeper, the audio stat guide](https://help.runkeeper.com/en/hc/the-audio-stat-guide)
