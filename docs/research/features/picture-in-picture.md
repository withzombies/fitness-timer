# Picture in Picture timer

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Set aside | Not now | iPhone, iPad | Large | — | Changes "foreground only" |

## Executive summary

The idea: the FIT TMR clock floats in a small window over other apps. An athlete can watch a movement video, read the day's workout in a browser or change the music, and still see the time.

The problem is real for athletes who follow a workout on another app or a website. Today FIT TMR stops its cues when it leaves the screen, and the athlete cannot see the time until they return.

The recommendation is **not now**. Apple built Picture in Picture for video and video calls. A timer must draw itself as a video and keep an audio session active in the background. That conflicts with FIT TMR's foreground-only design. The best-known floating timer, Pop Out Timer, had an update rejected after more than 20 approvals and needed four months, an appeal and a suggested guideline change before Apple approved it again. Apple told its developer that such decisions are made case by case. The small window also hides the large phase colours and the round schedule that make FIT TMR easy to read across a gym.

The largest risks are App Review and energy use. Drawing frames for a whole workout costs battery, and a later review can still reject the approach.

For a clock outside the app, [Live Activities](live-activities.md) is the supported path: the system draws the countdown on the Lock Screen and in the Dynamic Island with no background running.

## Design guidance

This feature is set aside. The points below say what a design must get right if it is reopened, and what FIT TMR does instead.

- **What the app does today.** The timer is full screen and stays awake while a workout runs in the foreground. On iOS 27 and later the iPhone can show a full-screen timer on a TV through AirPlay mirroring or a cable ([external display](external-display.md)). The recommended clock outside the app is [Live Activities](live-activities.md).
- **How a person starts it.** Only with a tap on a clear Picture in Picture button on the workout screen. Apple's documentation says to start Picture in Picture only from a person's action, and that App Review rejects apps that start it in code. Use the system Picture in Picture start and stop images.
- **States.** Before start: no floating window. Running: the window shows the phase colour (orange work, blue rest), the time and the round, readable at the smallest window size. Paused: show "Paused" in text, not only a frozen clock. Finished: show "Done" and stop the window. Unavailable: hide the button when the device or the moment does not allow Picture in Picture, for example during a FaceTime call.
- **Small window.** Show only the phase name, the large digits and the round. Do not try to fit the round schedule.
- **Return to the app.** Tapping the window returns to the full workout screen at the same moment, with no reset.
- **Copy.** Short, verb first: "Float timer". All text goes through the String Catalog in all 11 languages.
- **Visual language.** Near-black background `#0B0B0C`, chalk text `#F4F2EE`, orange work `#FF6B1A`, blue rest `#4DA3FF`, Barlow Condensed digits. Large controls for a sweaty hand on the main screen.
- **Accessibility.** The phase must be in text as well as colour. The floating window is a video, so VoiceOver cannot read its parts; the main app must still give VoiceOver the full state. Respect Reduce Motion when the window animates.
- **iPhone, iPad and Apple Watch.** iPhone and iPad only. The watch has no Picture in Picture.
- **What not to do.** Do not start Picture in Picture by itself when the athlete leaves the app without a clear choice. Do not take the Now Playing slot or stop the athlete's music.
- **Human Interface Guidelines:** [Playing video](https://developer.apple.com/design/human-interface-guidelines/playing-video).

## Background

### What this feature enables

- An athlete follows a coach's movement video in a browser during an Intervals session. The floating clock shows work or rest over the video.
- A CrossFit athlete reads the day's workout on the gym's website during an AMRAP and keeps the time in a corner.
- A lifter changes the music app's playlist during a rest and still sees the rest countdown.

**The Apple technology in plain words.** *Picture in Picture* (PiP) shows a small video window that floats above other apps. People can move it to a corner, resize it or slide it off the edge. Apple's player supports it for video. A custom app can also feed PiP its own frames through a video *layer*: the app draws each frame of the clock as an image and hands it to the system. For custom players, Apple asks the app to set up its audio session and background modes for media playback. Since iOS 15, video-call apps have a separate PiP path that behaves like FaceTime. PiP is not available on Apple Watch.

### How other apps do it

**Pop Out Timer (App Store and Michael Tsai's blog).** The app "plays a video of a timer using Picture in Picture so the timer is always on screen." It offers a timer, a stopwatch, a Pomodoro timer and a clock, with colours, aspect ratios and sounds. The listing says free placement anywhere and a smaller window are not possible "due to system restrictions of iOS". In September 2020 App Review rejected an update after more than 20 earlier approvals; the developer was told decisions were made on a "case-by-case basis". On January 4, 2021, version 3.1.4 went live after a series of rejections, an official appeal and a suggested change to an App Review guideline.
- What works: a simple, readable clock in the PiP window, and Start and Pause shortcut actions.
- Avoid: building the product on an approval that App Review can withdraw.

**Floatory: Floating Clock PiP (App Store).** Shows the current time, and optionally the date and network speed, as a floating PiP window over other apps. The listing does not say how PiP starts.
- Lesson: several small apps on the Store use PiP for non-video content. Their listings do not show how they pass review.

**YouTube (MacRumors, July 2022).** PiP starts when the person plays a video and swipes up to leave the app; the video moves into a small player. YouTube limited PiP by region and by Premium subscription, and limited music videos to Premium.
- What works: PiP follows a clear action on content that is already video.
- Lesson: PiP is a video feature first. A timer is not video.

**FaceTime-style video calls (Apple documentation).** Apple gives video-call apps their own PiP path. PiP starts by default when the person leaves the app with a full-screen call view. The PiP window does not take touch events, so the app cannot add buttons to it.
- Lesson: Apple adds PiP paths for specific content types. No path exists for timers.

**A notes app asking App Review (Apple Developer Forums thread 839424).** In July 2026 a developer asked whether a user-started "Float Note" feature with the public PiP APIs would pass review. The thread has no answer.
- Lesson: the policy question is still open in public.

**Lessons for FIT TMR**

- Floating timers exist, but their approval is case by case.
- PiP needs a clear tap to start, a readable small layout and a way back to the full screen.
- The system-drawn countdown in [Live Activities](live-activities.md) gives a clock outside the app with no frame drawing and no background mode.

### Why we would do it

- The athlete sees the clock over any app.
- The athlete can use other apps without losing the time.
- Other floating timers show there is demand.

### Why we might not

These are the reasons the feature was set aside.

- The approval history shows this use is accepted case by case, not by rule.
- A custom PiP player needs an audio session and background modes for media playback, and continuous frame drawing. This conflicts with the foreground-only design.
- The floating window hides the large phase colours and round schedule that define the product.
- Energy use is high for a timer: the app draws frames for the whole workout.
- The watch target has no equivalent.

### How it fits FIT TMR today

- `FitnessTimer/App/FitnessTimerApp.swift` calls `session.setForeground(phase == .active)` on every scene phase change, and `FitnessTimer/Timing/TimerSession.swift` stops updates when the app leaves the foreground.
- `FitnessTimer/Services/AudioCuePlayer.swift` activates the `.playback` audio session with `.mixWithOthers` only to play cues.
- `Configuration/FitnessTimer-Info.plist` declares no `UIBackgroundModes`.
- `FitnessTimer/Features/ExternalTimerView.swift` already draws a controls-free, full-screen timer for a TV. A PiP layout would be a smaller version of the same idea.
- There is no AVKit code in the project.

## Technical plan

Do not build this now. If it is reopened, it would take:

- A pure layout model for the small window (phase, digits, round) with unit tests for each mode and phase, in the style of `FitnessTimerTests/TimerReadoutTests.swift`.
- A renderer that draws the layout into image buffers once per second and feeds an `AVSampleBufferDisplayLayer`.
- An `AVPictureInPictureController` with a sample-buffer content source, started only from a button tap. Restore the full workout screen in the restore delegate method.
- `Configuration/FitnessTimer-Info.plist`: `UIBackgroundModes` with `audio`, and an audio session that stays active while PiP shows. This must not take the Now Playing slot or stop the athlete's music.
- `FitnessTimer/Timing/TimerSession.swift`: keep updates running while PiP is active.
- Verification: a device test for battery use over a 20-minute workout, the music-mix behaviour, and a return from PiP at each phase.

**When to revisit.** If background execution becomes a product goal, test a PiP prototype against the then-current App Review Guidelines and ask for a pre-review through App Review's contact form before design work starts. Prefer [Live Activities](live-activities.md) first.

## Research

### Platform availability

- PiP for custom content: iOS and iPadOS, through `AVPictureInPictureController` with an `AVPlayerLayer` or `AVSampleBufferDisplayLayer`.
- Video-call PiP: iOS 15 and later. `MTKView` as a source view: iOS 18 and later.
- Not available on watchOS.

### Entitlements, capabilities and Info.plist keys

- `UIBackgroundModes` → `audio` (the "Audio, AirPlay, and Picture in Picture" background mode). No entitlement for content PiP.

### App Review and policy notes

- Apple's custom-player guide: "Only begin PiP playback in response to user interaction and never programmatically. The App Store review team rejects apps that fail to follow this requirement."
- The App Review Guidelines page, as read, has no text that names Picture in Picture. The last part of the page was not read.
- Guideline 2.5.4 limits background services to their intended purposes.
- Pop Out Timer's history shows case-by-case decisions.

### Open questions

- Does App Review accept a timer in PiP today? Public sources do not answer this.
- What is the battery cost of one frame per second for 20 minutes? Not measured.

### Sources

- [Michael Tsai, Pop Out Timer rejected from the App Store](https://mjtsai.com/blog/2020/09/30/pop-out-timer-rejected-from-the-app-store/)
- [Apple Developer Forums, floating content via AVSampleBufferDisplayLayer PiP](https://developer.apple.com/forums/thread/839424)
- [Pop Out Timer Stopwatch Clock on the App Store](https://apps.apple.com/app/id1352722326)
- [Floatory: Floating Clock PiP on the App Store](https://apps.apple.com/app/id6760526872)
- [MacRumors, YouTube rolling out Picture-in-Picture support on iOS](https://www.macrumors.com/2022/07/11/youtube-picture-in-picture-support/)
- [Adopting Picture in Picture in a custom player, Apple Developer Documentation](https://developer.apple.com/documentation/avkit/adopting-picture-in-picture-in-a-custom-player)
- [Adopting Picture in Picture for video calls, Apple Developer Documentation](https://developer.apple.com/documentation/avkit/adopting-picture-in-picture-for-video-calls)
- [App Review Guidelines, Apple Developer](https://developer.apple.com/app-store/review/guidelines/)
- [Playing video, Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/playing-video)
