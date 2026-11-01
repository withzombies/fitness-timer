# App Clips

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Set aside | Not now | iPhone, iPad | Large | [Presets](presets.md), a URL route (not built) | None |

## Executive summary

The idea: a gym posts a code on the wall. An athlete scans it with an iPhone and a small part of FIT TMR opens at once, with the gym's workout already set up, for example "EMOM 12 × 1:00". The athlete does not install the full app first.

The problem it solves is distribution, not training. A coach who wants a whole class on the same timer cannot ask everyone to install an app first. An App Clip removes that step. People who already use FIT TMR gain nothing new.

The recommendation is **not now**. An App Clip needs a new target, an App Store Connect setup and a way to open FIT TMR on a given setup. FIT TMR has no such route today. Apple requires every App Clip feature to be in the full app too, so the clip adds a way in, not a feature. The full app is already small and offline. The effort is large because of the new target and its review, testing and printed codes.

The open decision is whether a gym-partner channel exists. Without one, nobody posts the codes.

The largest cost is upkeep: a second target to build, test and release with every version, for a channel with no users yet.

## Design guidance

This feature is set aside. The points below say what a design must get right if it is reopened.

- **What the app does today.** People install FIT TMR from the App Store. On iPhone and iPad they save named presets and start one from the Presets screen. There is no link or code that opens a setup.
- **Where it starts.** A printed App Clip Code or QR code on a gym wall or whiteboard, a link in Messages, or a Safari banner. The App Clip card shows a title (30 characters or fewer), a subtitle (56 characters or fewer) and the action verb "Open".
- **States.** Card: the workout name and its shape ("EMOM · 12 rounds · 1:00"). Launched: open straight on the setup with START, no splash screen and no account. Running and paused: the same workout screen as the full app. Finished: a polite, single offer to get the full app at the natural pause, never during the workout. Unavailable: the link has no valid setup; open the default EMOM and say "This code has no workout. Choose one."
- **No account, no settings.** Apple asks App Clips to avoid accounts, tab bars and settings. Keep one linear flow: card → setup → workout.
- **Copy.** Short, verb first, in the athlete's words: "Scan to start today's WOD." All text goes through the String Catalog in all 11 languages. Apple trademarks such as "App Clip" stay in English.
- **Visual language.** Near-black background `#0B0B0C`, chalk text `#F4F2EE`, orange work `#FF6B1A`, blue rest `#4DA3FF`, Barlow and Barlow Condensed digits, large controls for a sweaty hand. The card image is a photo or graphic, not a screenshot and not text.
- **Accessibility.** The clip has the same VoiceOver labels, Dynamic Type and Reduce Motion support as the full app. Do not put the workout shape in colour alone.
- **iPhone, iPad and Apple Watch.** iPhone and iPad only. App Clips do not exist on watchOS.
- **What not to do.** Do not use the clip only for marketing. Do not ask for an install more than once. Do not change or animate the generated App Clip Code.
- **Human Interface Guidelines:** [App Clips](https://developer.apple.com/design/human-interface-guidelines/app-clips).

## Background

### What this feature enables

- A CrossFit coach writes the day's EMOM on the whiteboard and sticks an App Clip Code next to it. Twelve athletes scan it and all start the same timer, without twelve installs.
- A gym prints a "Tabata 20/10 × 8" code on the rower. A visitor scans it and starts the intervals at once.
- An athlete sends a friend a link in Messages. The friend taps it and runs the same Intervals setup.

**The Apple technology in plain words.** An *App Clip* is a small part of an app that iOS downloads and opens without a full install. People open it by scanning an App Clip Code, a QR code or an NFC tag, by tapping a link in Messages or Safari, or from Maps and Siri suggestions. The system first shows an *App Clip card* with an image, a title and an Open button. The clip is a separate target inside the full app's project, and the full app must include all of its features. The clip does not appear on the Home Screen, and the system removes it after a period of no use. It cannot run in the background. It can schedule notifications for up to 8 hours after launch. Since iOS 16.4, App Store Connect generates a default link of the form `https://appclip.apple.com/id?p=<bundle ID>`, so the app needs no website for one experience. Size limits: 10 MB on iOS 15 and earlier, 15 MB on iOS 16, and on iOS 17 and later up to 100 MB if the clip supports only digital launches or uses the demo link. Codes, QR codes and NFC tags use the smaller limit otherwise.

### How other apps do it

**Apple's "free workout" demo App Clip (documentation and HIG).** Apple names fitness as a use case: "a fitness app might offer an App Clip with a free workout", and the HIG adds "and a guided meditation". When the workout ends, the clip shows a prompt to install the full app. Demo clips can use the larger size limit.
- What works: the clip delivers one complete workout before it asks for anything.
- Copy: let the athlete finish the workout, then offer the full app once.
- Avoid: a demo clip makes most sense when the full app has a purchase or subscription. This document does not record FIT TMR's price model.

**Fruta, Apple sample code.** A smoothie app with an App Clip target. The clip reuses the shared code and uses a compile condition (`APPCLIP`) to add only the clip's extra parts, such as the App Store overlay that recommends the full app.
- What works: one code base, one compile condition, no duplicated views.
- Copy: if FIT TMR adds a clip, share `FitnessTimer/Domain`, `FitnessTimer/Timing` and the workout views, and add only the launch route and the overlay.

**GymMaster member app (vendor blog).** Gyms show a QR code on a front-desk screen or tablet. Members open "Scan" in the GymMaster member app and scan it to check in to the facility or a class. The article describes the check-in from inside the member app and does not mention App Clips.
- What works: gyms already put QR codes at the desk and members already scan them.
- Lesson: gym software uses QR codes with the full app installed. Public sources found no gym or fitness-class App Clip.

**Lessons for FIT TMR**

- The fitness App Clip pattern Apple describes is a demo workout, not a gym-wall timer.
- Gyms already use QR codes, so the physical habit exists. The partner channel does not exist for FIT TMR.
- A clip is cheap only when the full app already has a link route and presets to open.

### Why we would do it

- A coach can put a whole class on one timer with one code.
- Athletes try FIT TMR without an install.
- The default App Clip link needs no website.

### Why we might not

These are the reasons the feature was set aside.

- App Clips need an internet connection to download, a new target, an App Clip experience in App Store Connect and, for more than one experience, an associated domain. The full app is already small and offline.
- Guideline 2.5.16(a): "all App Clip features and functionality must be included in the main app binary." The clip adds distribution only.
- FIT TMR has presets on iPhone and iPad, but no URL route: the app declares no URL types and handles no incoming link or user activity. A clip would need that route first.
- App Clips cannot run in the background, so the clip is foreground only like the full app. Notifications are limited to 8 hours after launch. App Clips cannot write to CloudKit.
- No gym-partner channel exists to post the codes.

### How it fits FIT TMR today

- `FitnessTimer/Domain/WorkoutPreset.swift` and `FitnessTimer/Persistence/WorkoutLibrary.swift` model and store named presets. `FitnessTimer/Features/PresetsView.swift` loads or starts one.
- `FitnessTimer/Domain/WorkoutConfiguration.swift` holds the setup that a link would need to encode.
- `FitnessTimer/App/FitnessTimerApp.swift` has one `WindowGroup` and no `onOpenURL` or `onContinueUserActivity` handler.
- `Configuration/FitnessTimer-Info.plist` sets `UIApplicationSupportsMultipleScenes` to `true` and declares no `CFBundleURLTypes`.
- The project has no App Clip target, no entitlements file and no associated domains.

## Technical plan

Do not build this now. If it is reopened, it would take:

1. **A link route in the full app first.** A pure, `Sendable` parser that turns URL query items into a `WorkoutConfiguration` and rejects values outside the setup ranges. RED: parser tests for each mode, for a missing value and for an out-of-range value. GREEN: the parser. Then an `onContinueUserActivity` handler in `FitnessTimer/App/FitnessTimerApp.swift` that loads the setup, with a UI test that launches with a link. The same route serves [App Intents](app-intents-siri.md), [widgets](widgets.md) and [controls](controls.md).
2. **An App Clip target** in `FitnessTimer.xcodeproj/project.pbxproj` with bundle ID `dev.aquilon.fitnesstimer.Clip`, signed by team `ZHKQWG3G6W`, with the `com.apple.developer.parent-application-identifiers` entitlement. Share the domain, timing and workout view folders through filesystem-synchronized membership. Add an `APPCLIP` compile condition for the App Store overlay only.
3. **App Store Connect:** an App Clip experience with card image and copy in all 11 languages; the default link `https://appclip.apple.com/id?p=dev.aquilon.fitnesstimer.Clip` plus query items for the setup.
4. **Verification:** add the clip to `Scripts/verify.sh` builds and to a shared scheme; test the launch on a device; print and scan one App Clip Code.

**When to revisit.** If a gym-partner channel appears and the link route from step 1 ships for another feature, the default App Clip link is a low-cost first step.

## Research

### Platform availability

- App Clips: iOS and iPadOS 14 and later. Not on watchOS, macOS, tvOS or visionOS.
- Default App Clip link: iOS 16.4 and later.
- Size: 10 MB (iOS 15 and earlier), 15 MB (iOS 16), up to 100 MB on iOS 17 and later for digital-only launches or the demo link.

### Entitlements, capabilities and Info.plist keys

- `com.apple.developer.parent-application-identifiers` on the clip; `com.apple.developer.associated-appclip-app-identifiers` on the full app; `com.apple.developer.on-demand-install-capable` on the clip; `NSAppClip` in the clip's Info.plist. Confirm in Xcode when the target is added.
- Associated domains only for advanced experiences or launches on iOS 16.3 and earlier.

### App Review and policy notes

- Guideline 2.5.16(a): all App Clip features must be in the main app, and App Clips cannot contain advertising.
- App Clips cannot use HealthKit, App Intents or Background Tasks at runtime, cannot register custom URL schemes and cannot run in the background.
- App Clips can include a widget extension for Live Activities only.

### Open questions

- Does a gym-partner channel exist? This is a business question.
- What is FIT TMR's price model? A demo clip makes most sense if the full app has a purchase.

### Sources

- [What's new in App Clips, WWDC23 session 10178 notes](https://wwdcnotes.com/documentation/wwdc23-10178-whats-new-in-app-clips/)
- [App Review Guidelines, Apple Developer](https://developer.apple.com/app-store/review/guidelines/)
- [App Clips, Apple Developer Documentation](https://developer.apple.com/documentation/appclip)
- [Choosing the right functionality for your App Clip, Apple Developer Documentation](https://developer.apple.com/documentation/appclip/choosing-the-right-functionality-for-your-app-clip)
- [Fruta: Building a feature-rich app with SwiftUI, Apple sample code](https://developer.apple.com/documentation/appclip/fruta-building-a-feature-rich-app-with-swiftui)
- [App Clips, Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/app-clips)
- [GymMaster, check in with the member app](https://www.gymmaster.com/blog/check-in-with-member-app/)
