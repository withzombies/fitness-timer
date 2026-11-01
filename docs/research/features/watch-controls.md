# Watch controls

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Do | Apple Watch | Large | [App Intents](app-intents-siri.md), [Controls](controls.md) | None |

## Executive summary

An athlete can put a "Start Rest" or "Start last workout" button in the Apple Watch Control Center, in the Smart Stack under the watch face, or on the Apple Watch Ultra Action button. One tap opens FIT TMR on the watch and the timer starts.

Many lifters leave the phone in the bag and use only the watch. Today, to start a rest, they raise the wrist, open FIT TMR, scroll to Rest and tap Start. Between heavy sets that is slow. The watch app has no control, complication or shortcut today.

We recommend this work after [App Intents](app-intents-siri.md) and the iPhone [controls](controls.md). It reuses the same two buttons, but the watch needs its own extension, so it is more than a week. Each button runs on the watch and controls only the watch timer. There is no open product decision beyond the "Start Rest" meaning in [App Intents](app-intents-siri.md).

The largest risk is confusion between the phone and the watch. If FIT TMR offers controls in both apps, the watch shows only the watch controls. The phone controls would not appear on the watch anyway, because they open the phone app. We must never suggest that a watch control starts the phone timer.

## Design guidance

- **Where it appears.** Watch Control Center (press the side button, scroll down, tap Edit), the Smart Stack (turn the Digital Crown from the watch face, then edit) and, on Apple Watch Ultra, Settings > Action Button. FIT TMR shows nothing new in its own screens.
- **The two controls.** The same as on iPhone: **Start Rest** and **Start last workout**. "Last workout" means the watch's own last selected mode and setup, not the phone's.
- **What the system shows.** A symbol, a title and a tint, drawn by the system in its own style. Use the same symbols as iPhone (`timer` and `play.circle`, to confirm with a designer) and the orange `#FF6B1A` tint.
- **States.**
  - *Gallery:* title and symbol, with a placeholder subtitle "Opens FIT TMR".
  - *Before start:* tap → the FIT TMR watch app opens with the three-second lead-in, the beeps and the haptic cues.
  - *Running:* tap → the watch app opens on the running workout. It is not restarted. In Rest mode during work, "Start Rest" starts the recovery.
  - *Paused:* tap → the watch app opens on the paused workout.
  - *Finished:* tap → a new workout starts.
  - *Unavailable:* no stored mode on the watch → the watch app opens at mode selection with a short message.
- **Copy (String Catalog, all 11 languages).** Use the same keys as [controls](controls.md): "Start Rest" (exists), "Start last workout" (new, draft) and "Opens FIT TMR" (new, draft). Watch screens are narrow: check that German, Russian and Spanish titles fit in the Smart Stack and Control Center sizes.
- **FIT TMR visual language.** The controls use system templates. The link to FIT TMR is the orange tint and the watch screen that opens: `#0B0B0C` background, chalk `#F4F2EE`, Barlow Condensed digits, orange work, blue `#4DA3FF` rest and the progress ring.
- **Accessibility.** The title is the VoiceOver label. Use the full action ("Start Rest"). No information in colour alone.
- **iPhone, iPad and Apple Watch.** Watch controls run on the watch and control the watch timer. iPhone controls run on the phone. Never show a phone state on the watch, and never say "synced".
- **What not to do.** No Pause/Resume switch until the extension can read a running workout. No control that only opens the app. No text that implies phone/watch synchronization.
- **Human Interface Guidelines:** [Controls](https://developer.apple.com/design/human-interface-guidelines/controls) and [Action button](https://developer.apple.com/design/human-interface-guidelines/action-button). Note: the Controls page (last changed June 2024) still says "Not supported in watchOS". Apple's watchOS 26 session and the WidgetKit documentation describe watch controls. Follow the iPhone guidance until Apple updates the page.

## Background

### What this feature enables

- **Phone in the bag.** A lifter trains with only the watch. After each set, he presses the side button to open Control Center, taps "Start Rest", and the watch counts down the recovery.
- **From the watch face.** A CrossFit athlete puts "Start last workout" in the Smart Stack. Before class she turns the Digital Crown and taps it; the EMOM starts on the wrist.
- **Apple Watch Ultra.** A runner sets the Ultra Action button to "Start Rest" for interval recovery on a track.

**The Apple technology in plain words.** A *control* is a small button or switch that the system draws; it runs one App Intent (see [controls](controls.md)). From watchOS 26, people place controls in the watch *Control Center* and in the *Smart Stack* (the stack of cards below the watch face), and on Apple Watch Ultra on the [Action button](action-button.md). Apple's rules: controls from an iPhone app can appear on the watch, but they run on the iPhone. iPhone controls that bring the iPhone app to the screen do not appear on the watch. A watch app builds its own controls with the same tools in a watch extension; they run on the watch. If both apps offer controls, the watch shows only the watch-app controls.

### How other apps do it

- **Apple's watchOS 26 model (WWDC25 session 334).** Apple says controls from an iPhone app can be added on the watch "even if you don't have a Watch app", and "the action is performed on the companion iPhone". It also says "controls whose actions foreground the iPhone app will not appear on Apple Watch". The session uses a configurable meditation timer control as its example ([transcript index](https://nonstrict.eu/wwdcindex/wwdc2025/334/)).
  - Works: a timer control is Apple's own example.
  - Lesson: FIT TMR's iPhone controls open the phone app, so they will not show on the watch. The watch needs its own.
- **iPhone controls in the watch Control Center.** In watchOS 26 the Control Center edit screen has a "From Your iPhone" section; a tap runs the action on the paired iPhone. MacRumors notes "Support is currently sparse" ([MacRumors](https://www.macrumors.com/how-to/use-iphone-control-center-buttons-on-apple-watch/)).
  - Avoid: a "From Your iPhone" FIT TMR control would start a phone timer from the wrist. That suggests synchronization we do not offer.
- **Apple Watch Stopwatch and Workout on the Ultra Action button.** Stopwatch: press once to start, again for a lap; the Action and side buttons together pause ([Apple Support](https://support.apple.com/HT213335)).
  - Works: a predictable first press and a second press that advances.
  - Copy: keep one clear first action. FIT TMR's watch controls have no second press.
- **Just Timers.** Lists iPhone, iPad and Apple Watch, with watch complications and Shortcuts. An old release said Siri Shortcuts could control timers from the watch. A later release says a long-standing watch-to-phone sync issue "should" be fixed ([App Store](https://apps.apple.com/us/app/just-timers/id1453573845)).
  - Lesson: syncing timers between phone and watch is hard to get right. FIT TMR keeps the two timers separate on purpose.

**Lessons for FIT TMR**

- Build watch-app controls; the iPhone controls will not appear on the watch.
- Keep each control local to its device and say so.
- Use the same two buttons as iPhone, so people learn one set.
- Expect sparse third-party use and test on a device.

### Why we would do it

- The Ultra Action button, the watch Control Center and the Smart Stack give the independent watch app a fast start without a complication.
- iPhone controls that open the iPhone app do not appear on the watch, so the watch needs its own.
- Controls are user-configurable on the watch from watchOS 26.

### Why we might not

- A second extension target and App Group entitlements for the watch.
- The workout lives in watch app memory. A switch cannot pause it from the extension.
- The HIG Controls page has no watch guidance yet.
- Ultra Action button reliability problems are reported for watchOS 26 (see [Action button](action-button.md)).

### How it fits FIT TMR today

- The watch app (`FitnessTimerWatch/`) creates its own `TimerSession` and `WorkoutLibrary` in `FitnessTimerWatch/FitnessTimerWatchApp.swift`. Its settings live in its own `UserDefaults` through `makeWorkoutStore(arguments:)` in `FitnessTimer/Persistence/WorkoutStore.swift`.
- The watch target compiles the shared sources under `FitnessTimer/` except the files listed as membership exceptions in `FitnessTimer.xcodeproj/project.pbxproj`.
- No extension, no App Group and no App Intents. `Configuration/FitnessTimerWatch-Info.plist` sets `WKRunsIndependentlyOfCompanionApp`.
- The phone and the watch do not share sessions, settings or presets.

## Technical plan

### Changes to this repository

- `FitnessTimer.xcodeproj/project.pbxproj`: new target `FitnessTimerWatchWidgets` (new, watchOS app extension, bundle `dev.aquilon.fitnesstimer.watchkitapp.widgets`, checked-in `Configuration/FitnessTimerWatchWidgets-Info.plist` (new) with `NSExtension.NSExtensionPointIdentifier` = `com.apple.widgetkit-extension`), embedded in `FitnessTimerWatch`.
- App Groups on `FitnessTimerWatch` and `FitnessTimerWatchWidgets` with `group.dev.aquilon.fitnesstimer`, through checked-in entitlements files under `Configuration/` (new). The watch's group container is separate from the phone's; this shares nothing between devices.
- `FitnessTimerWatch/FitnessTimerWatchApp.swift`: the store moves to the App Group suite, as on iPhone (see [stored settings](stored-settings.md)).
- `FitnessTimerWatchWidgets/` (new): a `WidgetBundle` with the same two control types as `FitnessTimerWidgets/`. Share the control source files between both extension targets rather than copying them.
- The watch intents and registration from [App Intents](app-intents-siri.md).
- Version and signing must match the other embedded targets.

### Steps

1. Land the iPhone [controls](controls.md) and the watch intents. The intent tests from [App Intents](app-intents-siri.md) cover the behaviour.
2. Add the watch extension target, entitlements and `WidgetBundle`. Bootstrap configuration needs no artificial test.
3. Add the two controls to the watch bundle.
4. Run the fast checks and a watch build; the full `Scripts/verify.sh` gate runs in Xcode Cloud.

### Verification

- watchOS 26 or later simulator: the watch-app controls appear in the watch Control Center and the Smart Stack gallery. Tap each: the watch app opens and the correct mode runs. The iPhone controls must not appear, because they open the iPhone app.
- Check German, Russian and Spanish titles on the smallest watch simulator.
- Apple Watch Ultra Action button: physical device only. Report it as not verified if no Ultra is available.

## Research

### Platform availability

- `ControlWidgetButton`: watchOS 26.
- watchOS 26 places controls in Control Center, the Smart Stack and the Ultra Action button. Controls and widgets are configurable on the watch from watchOS 26 (`AppIntentControlConfiguration` with `AppIntentControlValueProvider`).

### Entitlements, capabilities and Info.plist keys

- App Groups on the watch app and the watch extension.
- Extension Info.plist: `NSExtension` with `NSExtensionPointIdentifier` `com.apple.widgetkit-extension`.

### App Review and policy notes

- Same as [controls](controls.md). Do not imply phone/watch synchronization.

### Open questions

- Does the watch extension read the watch app's App Group container without extra setup? Both need the entitlement; confirm provisioning on a device.
- When will the HIG Controls page cover watchOS? Re-read it before design sign-off.

### Sources

- [Controls collection (placement rules including watchOS)](https://developer.apple.com/documentation/widgetkit/controls-collection)
- [WWDC25 334: What's new in watchOS 26 (transcript index)](https://nonstrict.eu/wwdcindex/wwdc2025/334/)
- [ControlWidgetButton](https://developer.apple.com/documentation/widgetkit/controlwidgetbutton)
- [HIG: Controls](https://developer.apple.com/design/human-interface-guidelines/controls) (read through the page data, 2026-10-31)
- [HIG: Action button](https://developer.apple.com/design/human-interface-guidelines/action-button)
- [MacRumors: use iPhone Control Center buttons on Apple Watch](https://www.macrumors.com/how-to/use-iphone-control-center-buttons-on-apple-watch/)
- [Use the Action button on Apple Watch Ultra models (Apple Support)](https://support.apple.com/HT213335)
- [Just Timers (App Store)](https://apps.apple.com/us/app/just-timers/id1453573845)
