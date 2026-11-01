# Watch complications and Smart Stack widgets

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Do later | Apple Watch | Medium | [Widgets](widgets.md), [Watch controls](watch-controls.md), [Stored settings](stored-settings.md) | None |

## Executive summary

An athlete adds a small FIT TMR element to the watch face, for example "EMOM 10 × 1:00". At the gym they raise the wrist, tap it, and the workout starts with the usual 3-second lead-in. The same tile can also sit in the watch Smart Stack.

Today a person must press the Digital Crown, find FIT TMR in the app list, choose a mode and press Start. That is four steps with chalk on the hands. People who use the watch as their main timer have this problem every session.

We recommend this feature after the iPhone [widgets](widgets.md), because both share the launch link and the timeline code. The watch extension target comes from [watch controls](watch-controls.md). The effort is about a week when that target exists. The open decision: a tap starts the workout at once, or only opens that mode's setup.

The largest limit is content. The watch app has no presets, so a complication can only start a mode with its last setup. A watch-face element that shows only an app icon is weak; Apple's guidance says such static complications are less likely to stay on the face. Smart Stack "relevance" clues by place or by workout need location or Health permission, which the app does not ask for today; this plan uses only time-of-day clues.

## Design guidance

- **Where it appears.** On watch faces as a complication (circular, corner, rectangular, inline) and in the Smart Stack (rectangular). The person adds it when they edit the watch face, or from the Smart Stack edit screen. One complication for each mode: the person chooses EMOM, AMRAP, REST or INTERVALS when they configure it.
- **Content for each family.**
  - Circular: the mode symbol that the app already uses (EMOM rotating arrows, AMRAP flame, REST pause circle, INTERVALS repeat) with a short value below it ("×10", "12′").
  - Corner: the symbol, with the mode word as the curved label.
  - Rectangular and Smart Stack: line 1 the mode word, line 2 the last setup in Barlow Condensed digits ("10 × 1:00", "40/20 × 8", "12:00", "REST 2:30").
  - Inline: "EMOM 10 × 1:00".
- **States.**
  - Before start (normal): the mode and its last setup. A tap opens FIT TMR and starts that setup with the 3-second lead-in (see the open question).
  - No stored setup: show the mode default from the app.
  - Running or paused: no change on the face. A tap returns to the running workout. The app ignores the start request while a workout is locked. Do not show a countdown in the complication; the app owns the running state, and watchOS shows the open app when the wrist comes up.
  - Finished: no change.
  - Unavailable: complications work on every watch that runs watchOS 26. No special state.
- **Copy.** Reuse the mode names, which already have reviewed translations. The only new string is the gallery description. It is a draft and needs a reviewed translation in the String Catalog:

| English | de | es | fr | it | ja | ko | pt-BR | ru | zh-Hans | zh-Hant |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Start a mode from the watch face | Modus vom Zifferblatt starten | Empieza un modo desde la esfera | Lancer un mode depuis le cadran | Avvia una modalità dal quadrante | 文字盤からモードを開始 | 워치 페이스에서 모드 시작 | Inicie um modo pelo mostrador | Запуск режима с циферблата | 从表盘开始模式 | 從錶面開始模式 |

- **Visual language.** Full-colour faces: chalk `#F4F2EE` text, orange `#FF6B1A` for work-led modes and blue `#4DA3FF` for REST, on the face background. In the Smart Stack, use the near-black `#0B0B0C` background, as Apple's guidance asks for a background that has meaning. Digits in Barlow Condensed; check that the bundled font reaches the extension, and fall back to the system rounded font if it does not. Lines at least 2 points wide.
- **Tinted faces.** Many people use tinted faces, so design for them first. The mode symbol and word carry the meaning; colour is only extra. Supply symbols that look correct when the system tints them.
- **Accessibility.** VoiceOver reads "EMOM, 10 rounds of 1 minute, start" from the Foundation plural and duration styles. Do not rasterize text. No animation, so Reduce Motion needs no extra work. Do not depend on orange or blue alone to tell modes apart.
- **iPhone, iPad and Apple Watch.** This document is for Apple Watch only. The iPhone Lock Screen widgets in [widgets](widgets.md) use the same accessory families and share the drawing code, but show presets. iPad has no watch faces; this feature does not apply to it.
- **What not to do.** Do not show only the app icon when a mode can be shown. Do not show the running countdown or the round count. Do not show heart rate or workout history; the app does not collect them. Do not imply that the watch reads presets from the phone.
- **Human Interface Guidelines:** [Complications](https://developer.apple.com/design/human-interface-guidelines/complications) and the watchOS section of [Widgets](https://developer.apple.com/design/human-interface-guidelines/widgets).

## Background

### What this feature enables

- A CrossFit athlete uses the Modular face. The top-left circular slot shows the AMRAP flame with "12′". During the warm-up they tap it, and the 12-minute AMRAP starts with 3, 2, 1.
- A lifter has a rectangular complication "REST 2:30" on an Infograph-style face. Between sets they tap it to open the Rest timer instead of searching the app list.
- An athlete trains at 6:00 each morning. With a time-of-day relevance clue, the FIT TMR tile moves to the top of the Smart Stack near that time, so one turn of the Digital Crown shows it.

**How the Apple technology works.** A *complication* is a small element on a watch face, like the date or the weather. Since watchOS 9, complications are WidgetKit *accessory widgets*, the same kind of widget as on the iPhone Lock Screen. The families are circular, rectangular, inline and, on the watch only, corner. A small watch extension gives the system a *timeline* of entries; the app does not run while the face shows. A tap opens the app at a link. The *Smart Stack* is a list of widgets that the person opens by turning the Digital Crown on the watch face. In watchOS 26, the extension can give *relevance* clues, such as a time, a place or a fitness context, so that the system puts the widget at the top of the Smart Stack at the right moment. Place and fitness clues need permissions.

### How other apps do it

- **Apple Timer complication.** A blogger at leancrew.com reports that before watchOS 26.4 the Timer complication looked like a one-tap start but needed a second tap on a smaller button. After watchOS 26.4, "the timer starts immediately when you tap the complication." *What works:* the complication does what it shows. *Copy:* a complication labelled with a workout starts that workout. *Avoid:* a second confirmation screen after the tap.
- **Apple Workout app.** Apple's support page says the Smart Stack can hold a workout widget "that shows your three most recent workout types". Tech press reports that watchOS 26.4 made the workout type icon start a workout with a single tap again, after complaints that the watchOS 26 redesign added steps. *What works:* recent items, and one tap to start. *Copy:* show the last setup of the mode. *Avoid:* extra steps between the tap and the start.
- **SmartGym (strength training log).** Its help page lists circular and corner complications that show either "the App Icon, which will simply launch the app" or the week's workout count. The rectangular and Smart Stack options include "Up Next" (the next routine), a weekly summary and charts; one chart is interactive with arrow buttons. *What works:* a choice between a plain launcher and a launcher with data. "Up Next" is close to our idea. *Copy:* show the next workout's structure. *Avoid:* charts and history; FIT TMR stores no history.
- **Atlon WOD Timer (CrossFit timer).** Its App Store release notes for version 3.1.0 add "complications, including an automatic Rest timer, Round Timer, and Work to Rest ratio." *What works:* complications named after gym formats. *Copy:* one complication for each mode. *Avoid:* complications that need a workout session or Health data to fill them.
- **Streaks (habit tracker).** Its App Store page says "Streaks supports all Apple complication types" and that "Apple Watch widgets can be configured directly from clock face." *Copy:* support every accessory family, and let the person choose the mode in the face editor.

**Lessons for FIT TMR**

- A complication that shows a workout must start that workout in one tap.
- Show data in the larger families (mode and last setup); use the symbol in the small ones.
- Support all four accessory families so that the complication fits most faces.
- Keep history, heart rate and charts out; they need features the app does not have.

### Why we would do it

- The fastest way to start a workout on the watch: one tap from the face.
- Accessory widgets replace ClockKit complications and share code with the iPhone Lock Screen widgets.
- The Smart Stack can show the tile at the time a person usually trains, with a time-of-day clue.

### Why we might not

- The watch has no presets. A complication can launch only a mode with its last setup.
- Watch complications cannot run actions in place; a tap always opens the app. (Interactive accessory widgets exist only on iPhone and iPad.)
- The watch app stores its setups in `UserDefaults.standard`. The extension cannot read them until the store moves to an App Group (see [stored settings](stored-settings.md)).
- Place and fitness relevance clues need location or Health permission in the app and the extension. The app uses no location and no HealthKit today. Adding either is a product decision (see [HealthKit workout session](healthkit-workout-session.md)).
- A time clue for "usual training time" needs past start times. Storing them is a small history, and the README says the app has no workout history. A fixed time that the person sets avoids this, but adds a setting.

### How it fits FIT TMR today

- The watch app is in `FitnessTimerWatch/`. `FitnessTimerWatch/FitnessTimerWatchApp.swift` creates a `TimerSession` and a `WorkoutLibrary` from `makeWorkoutStore(arguments:)` in `FitnessTimer/Persistence/WorkoutStore.swift`.
- `WorkoutLibrary` (`FitnessTimer/Persistence/WorkoutLibrary.swift`) stores the open mode and each mode's last setup. The watch has no preset screen and no sync.
- `FitnessTimerWatch/WatchTimerRootView.swift` owns the watch navigation: the mode list, then `WatchWorkoutView` with setup, the running screen and the completed screen.
- The mode symbols are in `WorkoutMode.symbol` in `FitnessTimer/Domain/WorkoutConfiguration.swift`.
- The watch app has no extension, no App Group, no URL scheme, no location and no HealthKit use. `Configuration/FitnessTimerWatch-Info.plist` has no `CFBundleURLTypes`.

## Technical plan

### Changes to this repository

- `FitnessTimer.xcodeproj/project.pbxproj`: the `FitnessTimerWatchWidgets` target and App Group from [watch controls](watch-controls.md).
- `Configuration/FitnessTimerWatch-Info.plist`: `CFBundleURLTypes` with scheme `fittmr`.
- `FitnessTimerWatch/FitnessTimerWatchApp.swift` or `FitnessTimerWatch/WatchTimerRootView.swift`: `.onOpenURL` that parses the URL with `WorkoutLaunchURL` from [widgets](widgets.md), selects the mode in `WorkoutLibrary`, and starts the session when it is not locked.
- `FitnessTimerWatchWidgets/ModeComplication.swift` (new): families `accessoryCircular`, `accessoryRectangular`, `accessoryInline`, `accessoryCorner`; `.widgetLabel` for corner and circular; `AccessoryWidgetBackground` inside `containerBackground`. Configuration intent with a `WorkoutMode` parameter.
- `FitnessTimerWidgets/PresetTimelineProvider.swift` (from [widgets](widgets.md)): add `relevance()` that returns date clues; shared by both extensions.
- `FitnessTimer/Resources/Localizable.xcstrings`: the gallery description, with reviewed translations.

### Steps

1. Land `WorkoutLaunchURL` and its tests from [widgets](widgets.md).
2. RED: a unit test that the complication entry for each mode uses the stored last setup, and the mode default when none is stored (`InMemoryWorkoutStore`). GREEN: the entry builder. REFACTOR: none.
3. RED: a test that a launch URL selects the mode and starts it, and is ignored while a workout runs. GREEN: the watch URL handler.
4. Add the watch complication and `relevance()`. REFACTOR: one provider shared by both extensions.

### Verification

- `swiftformat --lint .`, `swiftlint lint --strict`, `Scripts/verify.sh` with both runtimes.
- watchOS simulator: add corner, circular, rectangular and inline complications to a face. Turn on Settings > Developer > WidgetKit Developer Mode to bypass Smart Stack limits and confirm that the date relevance clue brings the widget up.
- Check a tinted face and a full-colour face. Check German and Russian labels in the corner family.
- Cannot verify on simulator: place relevance and the real reload budget.

## Research

### Platform availability

- Accessory families on watchOS: `accessoryCircular`, `accessoryRectangular`, `accessoryInline` and `accessoryCorner`. `accessoryCorner` is watchOS 9 and later, watchOS only.
- `relevance()` on timeline providers, `WidgetRelevance`, `WidgetRelevanceAttribute(configuration:context:)`, `RelevantContext`, `RelevanceConfiguration`, `RelevanceEntriesProvider`: watchOS 26 and later; `RelevanceConfiguration` is watchOS only. RelevanceKit works only on watchOS; `import AppIntents` pulls it in.
- `RelevantContext` offers `.date(...)`, `.location(CLRegion)`, `.location(inferred:)`, a point-of-interest category variant, `.fitness(...)`, `.sleep(...)` and headphones.
- WidgetKit push updates reach watchOS 26.

### Entitlements, capabilities and Info.plist keys

- App Groups on the watch app and the watch extension.
- `CFBundleURLTypes` for the `fittmr` scheme in the watch Info.plist.
- Place clues: `NSLocationWhenInUseUsageDescription` and `NSWidgetWantsLocation` in the extension, only if place relevance is adopted. Fitness clues need HealthKit permission, which conflicts with the current watch policy.

### App Review and policy notes

- Guideline 2.5.16: widgets must relate to the app's content and function.
- Product policy: no phone/watch synchronization. Watch data is per device.

### Open questions

- Does a tap start the workout at once, or open the mode's setup? Apple's own Timer complication now starts at once. Recommendation: start at once; the 3-second lead-in and the Pause button make a wrong tap cheap.
- Does the point-of-interest `RelevantContext` variant need location permission? Apple's overview says place clues need permission in the app and the extension; the category method's exact need is unknown. Check the `RelevantContext/location(category:)` page.
- Which `FitnessCondition` values exist, and which permission do they need? Unknown; check the RelevanceKit page.
- Does the watch Smart Stack show the iPhone launcher widget as well as the watch complication? Unknown; check on a paired simulator pair.
- Can the extension use the bundled Barlow Condensed font? Unknown; check in the simulator.

### Sources

- [Creating accessory widgets and watch complications](https://developer.apple.com/documentation/widgetkit/creating-accessory-widgets-and-watch-complications)
- [WidgetFamily.accessoryCorner](https://developer.apple.com/documentation/widgetkit/widgetfamily/accessorycorner)
- [Increasing the visibility of widgets in Smart Stacks](https://developer.apple.com/documentation/widgetkit/widget-suggestions-in-smart-stacks)
- [RelevanceKit](https://developer.apple.com/documentation/relevancekit)
- [HIG: Complications](https://developer.apple.com/design/human-interface-guidelines/complications)
- [HIG: Widgets](https://developer.apple.com/design/human-interface-guidelines/widgets)
- [WWDC25 334: What's new in watchOS 26 (transcript index)](https://nonstrict.eu/wwdcindex/wwdc2025/334/)
- [Forum: AccessoryWidgetBackground with containerBackground on iOS 17](https://developer.apple.com/forums/thread/733200)
- [Apple sample: Emoji Rangers](https://developer.apple.com/documentation/widgetkit/emoji-rangers-supporting-live-activities-interactivity-and-animations)
- [leancrew.com: A less complicated complication](https://leancrew.com/all-this/2026/03/a-less-complicated-complication/)
- [Apple Support: Start a workout on Apple Watch](https://support.apple.com/en-us/101171)
- [iDrop News: One-tap workouts return in watchOS 26.4](https://www.idropnews.com/news/apple-watch-workout-app-fix-watchos-26-4/261299/)
- [SmartGym help: Complications and Smart Stack widgets](https://help.smartgymapp.com/article/140-complications-smart-stack)
- [CrossFit & WOD Timer by Atlon on the App Store](https://apps.apple.com/us/app/wodscribe/id1522683306)
- [Streaks on the App Store](https://apps.apple.com/us/app/streaks/id963034692)
- [App Review Guidelines 2.5.16](https://developer.apple.com/app-store/review/guidelines/)
