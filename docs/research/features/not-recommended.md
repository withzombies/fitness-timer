# Features reviewed and set aside

Each entry below was reviewed and set aside. Entries state what the feature is, why it does not fit FIT TMR now, and the condition that would reopen it. None of these are blocked by a technical impossibility. They conflict with the product's current foreground-only, mix-with-music, no-account design, or they cost more than they return.

## Camera rep counting with Vision and Create ML

**What.** Point the iPhone camera at the athlete. `VNDetectHumanBodyPoseRequest` returns body joints per frame. Create ML Components' `HumanBodyActionCounter` (iOS 16+) takes windows of poses and returns a cumulative repetition count. An action classifier trained in Create ML can label the movement. The count could replace the manual `addRound()` tap in AMRAP.

**Why not.** The app's modes count time, not reps. Only AMRAP has a manual count, and that count is rounds, not repetitions. Camera use needs `NSCameraUsageDescription`, a propped-up phone with a full-body view, and good light. CrossFit movements such as thrusters and box jumps need custom training data; Apple's counter targets simple repetitive motion. Accuracy failures during a timed workout frustrate more than a missed tap. The watch target cannot run it. Camera capture also conflicts with the current screen design, which shows a large clock, not a viewfinder.

**When to revisit.** If a product decision adds per-movement rep tracking, and if a pilot with `HumanBodyActionCounter` on three common movements reaches an accuracy the team accepts, revisit it as a separate iPad-first feature.

## tvOS app

**What.** A native tvOS target that shows the timer on a gym television. Several interval timers already ship Apple TV versions, for example HIIT-Counter, Workout Timer - HIIT and WOD, and Interval Timer · HIIT & Yoga.

**Why not.** A tvOS target is a new platform in `FitnessTimer.xcodeproj/project.pbxproj`, new UI for the focus engine and Siri Remote, a new scheme and a new test matrix in `Scripts/verify.sh`. The domain and timing code port cleanly, but every view in `FitnessTimer/Features/` is touch-first. AirPlay screen mirroring from the iPhone already puts the existing large clock on a television with no new code. The current product constraints name iPhone, iPad and Apple Watch only. Gym televisions are a class-business need, not a personal-timer need.

**When to revisit.** If users report mirroring as inadequate, or if a gym-owner segment becomes a goal, start with a landscape-only iPad layout review and a tvOS spike that reuses `TimerEngine` and `TimerSession`.

## visionOS app, or Designed for iPad on Apple Vision Pro and Mac

**What.** iPhone and iPad apps are available on Apple Vision Pro by default unless the developer opts out in App Store Connect under Pricing and Availability. Apps that use missing capabilities are excluded automatically. A native visionOS target or a Mac Catalyst build would be separate work.

**Why not.** Nobody does an EMOM in a headset. Mac users are not the target. The "Designed for iPad" compatibility path costs nothing to leave on, but it also receives no testing. The AGENTS.md rule to report device checks honestly means the team should either test on the visionOS simulator or opt out. The audio session behavior with `.mixWithOthers` and the screen keep-awake path through `isIdleTimerDisabled` are unverified on visionOS. A native visionOS app adds a platform with no user demand.

**When to revisit.** Before the first App Store release, make one decision: run the iPad build once on the visionOS simulator and keep availability on, or deselect "Make this app available on Apple Vision Pro". Record which. Revisit a native target only if usage data from that listing appears.

## iOS 27 NowPlaying framework and remote commands

**What.** The NowPlaying framework (WWDC26 session 312) replaces `MPNowPlayingInfoCenter` and `MPRemoteCommandCenter` with a declarative API. A model conforming to `MediaSessionRepresentable` is wrapped in a `MediaSession`, and the Lock Screen, Control Center, Dynamic Island and CarPlay show it. `MediaCommand` closures handle play, pause, next and previous. Adopting it would let an AirPods stem press pause the workout.

**Why not.** Registering as the Now Playing app takes the Now Playing slot from the user's music app. The headphone play/pause command then routes to FIT TMR, not to the music. The app's `AudioCuePlayer` uses `.playback` with `.mixWithOthers` on purpose so beeps sit on top of music. Becoming Now Playing contradicts that design. Lock Screen transport controls also imply the app runs in the background, which it does not. The remote-session path adds an app extension and push notifications.

**When to revisit.** If a product decision adds a background audio mode with continuous audible content, Now Playing becomes appropriate and the stem-to-pause control follows. See `background-cues.md`.

## Silent audio keep-alive in the background

**What.** Declare the `audio` value in `UIBackgroundModes` and play a silent or near-silent track so iOS does not suspend the app. The update loop then keeps running and cues fire when the screen is locked.

**Why not.** App Review Guideline 2.5.4 states that multitasking apps may use background services only for their intended purposes, such as VoIP, audio playback and location. Forum reports show rejections where reviewers could not find audible background content and asked the developer to remove the `audio` mode. Silent audio also drains the battery and blocks other apps' audio ducking logic. The current design needs no background execution: `TimerSession` derives elapsed time from the clock and reconciles on return, so the display is correct without a keep-alive. The honest path to background cues is scheduled local notifications, covered in `background-cues.md`.

**When to revisit.** Do not. If background cues are approved as a product change, implement them with notifications or with genuine audible content, never with silence.

## WKExtendedRuntimeSession on the watch

**What.** `WKExtendedRuntimeSession` keeps a watchOS app running after the wrist drops. Session types are self-care (up to 10 minutes), mindfulness (up to 1 hour), physical therapy and smart alarm (scheduled up to 36 hours ahead, runs up to 30 minutes). The session must start while the app is active. The app can play sounds and haptics during the session.

**Why not.** Apple's WWDC19 session states this API is for scenarios that are not workouts and that strenuous activities should use a workout API. A 10-minute self-care limit does not cover a 20-minute AMRAP, and the mindfulness type misdescribes a workout timer. AGENTS.md states the watch requests no extended runtime and that watchOS controls display sleep. The correct keep-alive for a workout is `HKWorkoutSession`, which is a separate product decision covered in `healthkit-workout-session.md`.

**When to revisit.** Only if a non-workout mode is added, for example a guided breathing or cool-down timer under 10 minutes. The Rest mode is still part of a lifting session and does not qualify.

## App Clips

**What.** A lightweight part of the app launched from a QR code, NFC tag, App Clip Code, Safari banner or a Messages link. Since iOS 17 the digital-invocation limit is 50 MB and the physical-invocation limit is 15 MB. A gym could post a code that opens a preset timer.

**Why not.** App Clips need an internet connection to install and a new target, an associated domain and an App Clip experience in App Store Connect. The full app is already small and offline. Guideline 2.5.16 requires all App Clip features to exist in the main app, so the clip adds distribution only. Notifications are time-limited and the clip cannot write to CloudKit. The app has no presets to deep-link into, and `UIApplicationSupportsMultipleScenes` is `false`, so there is no URL routing today.

**When to revisit.** If presets and a URL scheme ship, and if a gym-partner channel appears, the default App Clip link `https://appclip.apple.com/id?p=dev.aquilon.fitnesstimer.Clip` is a low-cost first step.

## Picture in Picture timer video

**What.** Render the clock into a video stream through `AVSampleBufferDisplayLayer` and present it with `AVPictureInPictureController`, so the timer floats over other apps. Pop Out Timer does this. In September 2020 App Review rejected an update after more than 20 earlier approvals. After an appeal, a crash fix for iOS 14.2 and an official suggested guideline change, version 3.1.4 went live in January 2021.

**Why not.** The approval history shows this use is accepted case by case, not by rule. The implementation needs the `audio` background mode, an active `.playback` audio session and continuous frame rendering, which conflicts with the foreground-only design. The floating window hides the large phase colors and round schedule that define the product. Energy use is high for a timer. The watch target has no equivalent.

**When to revisit.** If background execution becomes a product goal, test a PiP prototype against the then-current App Review Guidelines and ask for a pre-review through App Review's contact form before committing design work.

## Sources

- [HumanBodyActionCounter, Apple Developer Documentation](https://developer.apple.com/documentation/createmlcomponents/humanbodyactioncounter)
- [Build an Action Classifier with Create ML, WWDC20 session 10043](https://developer.apple.com/videos/play/wwdc2020/10043/)
- [Interval Timer · HIIT & Yoga on the App Store (tvOS)](https://apps.apple.com/us/app/id6771439087)
- [HIIT-Counter on the App Store (tvOS)](https://apps.apple.com/app/hiit-counter/id1288925021)
- [Manage availability of iPhone and iPad apps on Apple Vision Pro, App Store Connect Help](https://www.developer.apple.com/help/app-store-connect/manage-your-apps-availability/manage-availability-of-iphone-and-ipad-apps-on-apple-vision-pro)
- [Meet the Now Playing framework, WWDC26 session 312](https://developer.apple.com/videos/play/wwdc2026/312/)
- [WWDC26 session 312 digest, ivan-magda/wwdc26-notes](https://github.com/ivan-magda/wwdc26-notes/blob/main/sessions/312-now-playing-framework/digest.md)
- [WWDC26 iOS guide, Apple Developer](https://developer.apple.com/wwdc26/guides/ios/)
- [App Review Guidelines, Apple Developer](https://developer.apple.com/app-store/review/guidelines/)
- [Apple Developer Forums, repeated rejection under Guideline 2.5.4](https://developer.apple.com/forums/thread/826849)
- [Apple Developer Forums, app timer in the background](https://developer.apple.com/forums/thread/132078)
- [Using extended runtime sessions, Apple Developer Documentation](https://developer.apple.com/documentation/watchkit/using-extended-runtime-sessions) (title only through WebFetch)
- [Extended Runtime Sessions, WWDC19 session 251 transcript](https://nonstrict.eu/wwdcindex/wwdc2019/251/)
- [What's new in App Clips, WWDC23 session 10178 notes](https://wwdcnotes.com/documentation/wwdc23-10178-whats-new-in-app-clips/)
- [Michael Tsai, Pop Out Timer rejected from the App Store](https://mjtsai.com/blog/2020/09/30/pop-out-timer-rejected-from-the-app-store/)
- [Apple Developer Forums, floating content via AVSampleBufferDisplayLayer PiP](https://developer.apple.com/forums/thread/839424)
