# Apple Vision Pro and Mac

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Set aside | Do not do | Apple Vision Pro, Mac with Apple silicon | Small | None | None |

## Executive summary

This document covers two things. First, a native app for Apple Vision Pro or the Mac. Second, the free path where the App Store offers the existing iPad app on Vision Pro and on Macs with Apple silicon, with no new code.

Nobody does an EMOM in a headset, and the Mac is not where people train. No athlete has asked for either.

We recommend that we do not build a native Vision Pro or Mac app. One decision is still open and must be made **before the first App Store release**. By default, the App Store offers the iPad app on Vision Pro and on Apple silicon Macs. The team has not tested it there. The team must either run the app once on each platform's test destination and keep it available, or turn availability off in App Store Connect. Record which. This decision is small: about one day.

The largest risk is an untested listing. On those platforms the screen-awake setting, the haptics, the TV timer and the mix-with-music sound are either missing or not checked. A buyer could get a timer that sleeps or stays silent in the middle of a workout.

## Design guidance

If this feature is reopened, a design must get these points right:

- **Entry point.** On both platforms the app opens in a window. The setup screen must work in any window size; the app already uses size-driven layout, never device names.
- **Apple Vision Pro.** The window floats in the room. The clock must be readable at a glance from where the person stands. Apple warns against use near hazards and while moving around unsafe places; a design must not encourage training in a headset. Apps stay visible but dim when nobody looks at them, so the clock must still read when dim.
- **Mac.** Support resizing and full screen. Keyboard: Space to start or pause is the obvious shortcut, but it is not designed yet.
- **States.** Before start, running, paused and finished work as on iPad. Unavailable features must disappear cleanly: no haptics control where haptics do not exist, no empty space.
- **Visual language.** Near-black background (`#0B0B0C`), chalk text (`#F4F2EE`), orange for work (`#FF6B1A`), blue for rest (`#4DA3FF`), Barlow and Barlow Condensed. Keep it the same as iPad.
- **Accessibility.** VoiceOver, Dynamic Type and Reduce Motion as on iPad. No information in colour alone.
- **Copy.** No new strings are expected for the compatible path. Any new text goes through the String Catalog in all 11 languages.
- **What not to do.** Do not add 3D or immersive content to a timer. Do not promise a feature (screen awake, TV timer, haptics) that the platform does not deliver.
- **HIG.** [Designing for visionOS](https://developer.apple.com/design/human-interface-guidelines/designing-for-visionos) and [Designing for macOS](https://developer.apple.com/design/human-interface-guidelines/designing-for-macos).

What the current app does instead: it ships for iPhone, iPad and Apple Watch only. Its App Store availability on Vision Pro and Mac is the App Store default, which is on, until the team decides.

## Background

### What this feature enables

- A person with a Vision Pro downloads FIT TMR from the visionOS App Store and runs a short stretch-and-rest timer in a window while seated.
- A coach plans a class at a Mac desk and uses FIT TMR in a window to check an EMOM's total time.
- A home athlete puts a MacBook on a shelf and uses it as a large timer. This needs the screen to stay awake, which is not verified on Mac.

How the Apple technology works, in plain words. Vision Pro and Apple silicon Macs can run iPhone and iPad apps without changes. Apple calls this a *compatible app* or *Designed for iPad*. The App Store offers these apps by default. A developer can turn it off per platform in App Store Connect, under Pricing and Availability. On Mac, the developer can also mark the app as *verified*; unverified apps show "Not verified for macOS" on the store page. A *native* visionOS app or a Mac app (for example through Mac Catalyst) is a separate build with its own target and tests.

### How other apps do it

- **SmartWOD Timer** ([App Store](https://apps.apple.com/us/app/smartwod-timer-wod-clock/id1248966041)). A CrossFit timer listed for iPhone, iPad, Mac (Apple M1 or later), Apple Vision and Apple Watch. The page says "Designed for iPad. Not verified for macOS." *Lesson:* a large, active timer app leaves the default listings on and does not verify the Mac.
- **Interval Timer Pro** ([App Store](https://apps.apple.com/us/app/-/id395652793)). Listed for iPhone, iPad, Mac and Apple Vision (visionOS 1.0), with "Designed for iPad" and "Not verified for macOS". It promises to "continue to run even when screen is locked". *Avoid:* promises made for iPhone carry onto platforms where nobody checked them.
- **Interval Timer · HIIT & Yoga** ([App Store](https://apps.apple.com/us/app/id6771439087)). Ships native apps for iPhone, iPad, Apple Watch and Apple TV, and is also listed for Mac and Apple Vision, "Not verified for macOS". *Lesson:* even a developer who builds native apps for four platforms leaves Vision Pro and Mac on the compatible path, not a native one.
- **Gym Rest Timer** ([App Store](https://apps.apple.com/us/app/id1513430678)). Also "Designed for iPad. Not verified for macOS."

Lessons for FIT TMR:

- Timer apps in this category leave the default on and do not verify the Mac. None we found has a native Vision Pro or Mac timer.
- "Not verified" is honest but weak. AGENTS.md asks us to report device checks honestly, so we should either check or opt out.
- No app we found explains which features work on Vision Pro or Mac.

### Why we would do it

- The compatible path costs nothing to leave on.
- A few extra people may find the app.
- A native app is not needed to reach those people.

### Why we might not

These are the reasons the native apps were set aside, and the reasons the compatible path needs a decision.

- Nobody does an EMOM in a headset. Mac users are not the target.
- The compatible path costs nothing to leave on, but it also receives no testing. The AGENTS.md rule to report device checks honestly means the team should either test it or opt out.
- On Vision Pro, compatible apps have no AirPlay, so the TV timer cannot work. Core Haptics plays audio feedback instead of haptics. Audio playback may stop when the app moves to the background. Device cameras are not available.
- The audio session with mixing and the screen keep-awake path are unverified on Vision Pro.
- On Mac, a developer forum thread reports that the iOS screen keep-awake setting does not stop the Mac screen saver for an iPad app. An Apple engineer advised filing a bug. No fix is confirmed.
- The watch app does not run on Vision Pro; visionOS ignores watchOS apps.
- A native Vision Pro or Mac app adds a platform with no user demand.

### How it fits FIT TMR today

- `FitnessTimer.xcodeproj/project.pbxproj` sets `TARGETED_DEVICE_FAMILY = "1,2"` (iPhone and iPad) for the app and `4` for the watch. It sets no Mac Catalyst or visionOS build setting.
- `FitnessTimer/Services/ScreenAwakeController.swift` keeps the screen awake through the idle timer setting.
- `FitnessTimer/Services/AudioCuePlayer.swift` sets a playback audio session that mixes with other audio.
- `FitnessTimer/Services/HapticFeedbackPlayer.swift` hides haptics when the hardware reports no haptics support. What Vision Pro reports is not verified.
- `FitnessTimer/Features/TimerRootView.swift` adds the TV timer on iOS 27 and later.
- `Marketing/AppStore/release-preparation.md` holds the release checklist. It does not mention Vision Pro or Mac availability.

## Technical plan

The one-time decision, before the first App Store release:

1. Vision Pro: in Xcode, select the "Designed for iPad" Apple Vision destination for the FitnessTimer scheme and run the app in the visionOS simulator. Check: launch, setup in each mode, start an EMOM, the 3-2-1 sounds, pause and resume, reset, resize the window, VoiceOver labels. Check that the haptics button is hidden or works. Note what happens when you look away from the window.
2. Mac: on an Apple silicon Mac, run the Mac "Designed for iPad" destination (exact Xcode name not checked). Make the same checks. Leave a workout running past the screen saver delay and record if the display sleeps.
3. Decide per platform. If the checks pass and the gaps are acceptable, keep availability on, and on Mac use "Verify Compatibility" in App Store Connect. If not, deselect "Make this app available on Apple Vision Pro" or the Apple silicon Mac "Make this app available" checkbox.
4. Record the decision, the date and the evidence in `Marketing/AppStore/release-preparation.md`. Simulator checks do not prove device behaviour; say so.

No code change is needed for the decision. If a check shows a crash or a broken layout, fix it with a failing UI test first (RED), the minimum fix (GREEN), then refactor.

A native app (not recommended): a new visionOS or Mac Catalyst target in `FitnessTimer.xcodeproj/project.pbxproj`, a shared scheme, a new test plan in `TestPlans/` and a new run in `Scripts/verify.sh`. Effort: large.

When to revisit: revisit a native target only if usage data from the compatible listing appears.

## Research

### Platform availability

- iPhone and iPad apps are available on Apple Vision Pro by default unless the developer edits availability in App Store Connect. The setting is per app and applies to all versions.
- iPhone and iPad apps are available on Macs with Apple silicon (macOS 11 or later) unless the developer edits availability. The setting is per app.
- Exclusions named by Apple: apps that have been in the Kids category cannot be made available on visionOS. If an app uses universal purchase and already has a native visionOS or macOS version, the iOS app is not offered there. The earlier note that "apps that use missing capabilities are excluded automatically" was not confirmed by the pages read.
- Xcode 15 and later adds a "Designed for iPad" destination for iOS SDK apps, so the visionOS simulator can test the compatible app.
- Not available to compatible apps on visionOS: device camera capture, HealthKit data and AirPlay. Core Haptics plays audio feedback. Picture in Picture and AV routing are not supported.
- On visionOS, background apps stay visible but dim. Audio playback may stop when the app moves to the background.

### Entitlements, capabilities and Info.plist keys

- None for the compatible path.
- visionOS adds a rotate button only when `UISupportedInterfaceOrientations` is present. `Configuration/FitnessTimer-Info.plist` does not set it; check if the build adds it.

### App Review and policy notes

- Opting out of Vision Pro stops new downloads there. People who already downloaded the app keep it, but get no updates.
- Mac "Verify Compatibility" is one-way: once verified, the option goes away in App Store Connect.
- Roles that can change availability: Account Holder, Admin or App Manager.
- If a native visionOS or macOS app ships later, it replaces the iOS app on that store and existing users get the native app.

### Open questions

- Does the idle timer setting keep the display awake on Vision Pro? Not verified.
- Does the idle timer setting stop the Mac screen saver? A forum report says no; not verified by us.
- What does the haptics check report on Vision Pro? Not verified.
- Does the scene phase go inactive when the person looks away on Vision Pro, so the timer stops its cues? Not verified.
- Who makes the availability decision, and when? Pending before the first release.

### Sources

- [Manage availability of iPhone and iPad apps on Apple Vision Pro, App Store Connect Help](https://www.developer.apple.com/help/app-store-connect/manage-your-apps-availability/manage-availability-of-iphone-and-ipad-apps-on-apple-vision-pro)
- [Manage availability of iPhone and iPad apps on Macs with Apple silicon, App Store Connect Help](https://developer.apple.com/help/app-store-connect/manage-your-apps-availability/manage-availability-of-iphone-and-ipad-apps-on-macs-with-apple-silicon)
- [Making your existing app compatible with visionOS, Apple Developer Documentation](https://developer.apple.com/documentation/visionos/making-your-app-compatible-with-visionos)
- [Determining whether to bring your app to visionOS, Apple Developer Documentation](https://developer.apple.com/documentation/visionos/determining-whether-to-bring-your-app-to-visionos)
- [Apple Developer Forums, disabling the screen saver for an iPad app on an Apple silicon Mac](https://developer.apple.com/forums/thread/698318)
- [Designing for visionOS, Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/designing-for-visionos)
- [Designing for macOS, Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/designing-for-macos)
- [SmartWOD Timer - WOD Clock on the App Store](https://apps.apple.com/us/app/smartwod-timer-wod-clock/id1248966041)
- [Interval Timer Pro on the App Store](https://apps.apple.com/us/app/-/id395652793)
- [Interval Timer · HIIT & Yoga on the App Store](https://apps.apple.com/us/app/id6771439087)
- [Gym Rest Timer on the App Store](https://apps.apple.com/us/app/id1513430678)
