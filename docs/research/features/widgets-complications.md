# Widgets and watch complications

WidgetKit widgets on the Home Screen, Lock Screen and StandBy, and accessory widgets as Apple Watch complications, give FIT TMR one-tap launchers for saved workouts. Widgets must not show the running countdown; that is a Live Activity (see `live-activities.md`). Recommendation: **Do later**, after persistence of presets and after App Intents. A first version can launch the four mode defaults from `WorkoutConfiguration.defaults(for:)` without persistence, but the value comes from presets.

## What

- A widget extension with a `WidgetBundle`. Families: `systemSmall`, `systemMedium`, `accessoryCircular`, `accessoryRectangular`, `accessoryInline` on iOS; the same accessory families plus `accessoryCorner` on watchOS. `accessoryCorner` is watchOS only (watchOS 9 and later).
- A launcher widget. Tapping a preset opens the app with that configuration. Use `Link` or `.widgetURL(_:)` for this. Apple states that an interaction with `Button(intent:)` should do more than open the app.
- `Button(intent:)` and `Toggle(isOn:intent:)` for actions that complete in the extension. Today FIT TMR has no such action; it fits later features such as toggling a stored preset flag.
- `containerBackground(for: .widget)` is required since iOS 17. Omitting it shows "Please adopt containerBackground API".
- A configurable widget through `AppIntentConfiguration` with a `WidgetConfigurationIntent` whose parameter is a `WorkoutPresetEntity` (new, `AppEntity`), so people choose a preset per widget instance. WWDC26 session 277 presents configuration through App Intents and dynamic styling (full color, tinted and clear modes, `widgetAccentedRenderingMode`) as the foundation. The only item labeled new for iOS, iPadOS and macOS 27 is the `systemExtraLargePortrait` family.
- watchOS 26 Smart Stack relevance: implement `relevance()` in the timeline provider and return `WidgetRelevance` with `WidgetRelevanceAttribute(configuration:context:)` values. `RelevantContext` offers `.date(...)`, `.location(CLRegion)`, `.location(inferred:)`, a point-of-interest category variant, `.fitness(...)`, `.sleep(...)` and headphones. RelevanceKit works only on watchOS; `import AppIntents` pulls it in.

## Why

- Presets become one tap from the Home Screen, Lock Screen, StandBy and a watch face.
- Accessory widgets replace ClockKit complications and share code between the iOS and watchOS targets.
- The watch Smart Stack can show the launcher at the time people usually train, with a `.date` clue, and at a gym with a point-of-interest clue.
- Widget code reuses the domain types and the intents from `app-intents-siri.md`.

## Why not

- No presets exist. Sessions and settings are in memory only. Presets and their store are a product decision.
- A countdown in a widget is wrong for this app. The extension does not run while the widget is visible. `Text(timerInterval:countsDown:)` counts without reloads, but it cannot show a pause, a round change, a preparation phase or play a cue. Reloads have a budget of about 40 to 70 per day, with entries at least about 5 minutes apart. `TimerSession` is in the app process, so the widget cannot read it. A Live Activity is built for this.
- Interactive accessory widgets exist only on iPhone and iPad; watch complications open the app on tap.
- Location and fitness relevance clues need permissions in both the app and the extension. The app uses no location and no HealthKit today. Adding either is a product decision.

## How

### Changes to this repository

- Widget extension targets and App Group: as listed in `live-activities.md` and `controls-action-button.md` (`FitnessTimerWidgets`, `FitnessTimerWatchWidgets`, checked-in entitlements files in `FitnessTimer.xcodeproj/project.pbxproj` with `group.dev.aquilon.fitnesstimer`). All three features share them.
- `FitnessTimer/Domain/WorkoutLaunchURL.swift` (new): pure encoder and parser between `WorkoutConfiguration` and a URL such as `fittmr://start?mode=emom&work=60&rest=0&rounds=10`. Parsing calls the throwing initializer.
- `FitnessTimer.xcodeproj/project.pbxproj` the checked-in app Info.plist for `FitnessTimer`: `CFBundleURLTypes` with scheme `fittmr`. Add the same to `FitnessTimerWatch`.
- `FitnessTimer/App/FitnessTimerApp.swift` and `FitnessTimerWatch/FitnessTimerWatchApp.swift`: `.onOpenURL` that parses the URL and calls `session.start(_:)` when `session.isLocked` is false; otherwise show the existing locked state.
- Presets: reuse the `WorkoutStore` and preset store from `persistence-presets.md`. Do not add a second store. Depends on that product decision.
- `FitnessTimerWidgets/PresetLauncherWidget.swift` (new): `AppIntentConfiguration` with `SelectPresetIntent` (new, `WidgetConfigurationIntent`), `TimelineReloadPolicy.never`, reload from the app with `WidgetCenter.shared.reloadTimelines(ofKind:)` when presets change.
- `FitnessTimerWatchWidgets/PresetComplication.swift` (new): accessory families with `.widgetLabel` for corner and circular, `AccessoryWidgetBackground` inside `containerBackground`.
- `FitnessTimerWidgets/PresetTimelineProvider.swift` (new): `AppIntentTimelineProvider` with `relevance()` returning date clues; shared by both extensions.
- Previews: `FitnessTimerWidgets/WidgetPreviews.swift` (new) using `#Preview(as: .systemSmall)`; previews must not touch the store.

### Steps

1. RED: `FitnessTimerTests/WorkoutLaunchURLTests.swift` (new). Assert that encoding an Intervals configuration and parsing it back yields an equal `WorkoutConfiguration`, and that `work=0` for EMOM throws `ConfigurationError.invalidDuration`. GREEN: implement the encoder and parser. REFACTOR: none.
2. RED: `FitnessTimerTests/TimerSessionTests.swift`: add a test that `start(_:)` from a URL is ignored while `isLocked` is true. If `TimerSession.start` already guards this (it checks `!isLocked`), write the test against the app-level handler instead, in a new `FitnessTimerTests/LaunchURLHandlerTests.swift` with a fake session boundary.
3. Land the preset store from `persistence-presets.md`; its tests cover the data.
4. Add the extension targets and `WidgetBundle` in `FitnessTimer.xcodeproj/project.pbxproj`. Bootstrap needs no tests.
5. Add the launcher widget for mode defaults first. Add presets when persistence lands.
6. Add the watch complication and `relevance()`. REFACTOR: one provider shared by both extensions.

### Verification

- `swiftformat --lint .`, `swiftlint lint --strict`, `Scripts/verify.sh`.
- iOS simulator: add small and medium widgets; tap a preset; the app opens and starts. Lock Screen: add circular, rectangular and inline widgets. StandBy on a device in landscape while charging.
- Tinted and clear Home Screen modes: check the widget with `widgetAccentedRenderingMode`.
- watchOS simulator: add corner, circular, rectangular and inline complications to a face. Enable Settings > Developer > WidgetKit Developer Mode to bypass Smart Stack limits and confirm the `.date` relevance clue surfaces the widget.
- Cannot verify on simulator: real reload budget behavior, point-of-interest relevance, StandBy on a charger.

## Research

### Platform availability

- Interactive widgets (`Button(intent:)`, `Toggle(isOn:intent:)`): iOS 17 and later; accessory circular and rectangular are interactive on iPhone and iPad only.
- `containerBackground(for: .widget)`, `contentMarginsDisabled()`, `widgetContentMargins`: iOS 17, watchOS 10 and later.
- `accessoryCorner`: watchOS 9 and later, watchOS only.
- `relevance()` on timeline providers, `WidgetRelevance`, `RelevantContext`, `RelevanceConfiguration`, `RelevanceEntriesProvider`: watchOS 26 and later; `RelevanceConfiguration` is watchOS only. WidgetKit push updates reach watchOS 26.
- `systemExtraLargePortrait`: visionOS 26; iOS, iPadOS and macOS 27.

### Entitlements, capabilities and Info.plist keys

- App Groups on app, watch app and both extensions.
- `CFBundleURLTypes` for the `fittmr` scheme in both app Info.plist property sets.
- Location clues: `NSLocationWhenInUseUsageDescription` and `NSWidgetWantsLocation` in the extension, only if location relevance is adopted. Fitness clues need HealthKit permission, which conflicts with the current watch policy.

### App Review and policy notes

- Guideline 2.5.16: widgets must relate to the app's content and function.
- Guideline 4.4: disclose extensions; no ads or purchases in them.
- Product policy: no background timing, no phone/watch synchronization. Presets stored in the App Group are per device; do not describe them as synced.

### Comparable implementations

- Apple sample "Emoji Rangers": interactive widgets with `Button(intent:)`, accessory families, `TimelineEntryRelevance`, watchOS `relevance()` and `RelevanceConfiguration`. https://developer.apple.com/documentation/widgetkit/emoji-rangers-supporting-live-activities-interactivity-and-animations
- Apple sample "Backyard Birds": SwiftData persistence with configurable, interactive widgets and a watchOS target. https://github.com/apple/sample-backyard-birds
- MilanistaDev/ComplicationsForWidgetKitSample: WidgetKit watch complications sample, `accessoryCircular` only, Xcode 15.1 and watchOS 10. https://github.com/MilanistaDev/ComplicationsForWidgetKitSample

### Open questions

- Does the point-of-interest `RelevantContext` variant need location permission? Apple's overview says location clues need permission in app and extension; the category method's exact requirement is unknown. Check the `RelevantContext/location(category:)` page.
- Which `FitnessCondition` values exist and which permission they need? Unknown; check the RelevanceKit page.
- Should the launcher use the `fittmr` URL scheme or an `OpenIntent` with `URLRepresentableIntent`? The URL scheme is simpler and testable as a pure function.
- Does the watch Smart Stack show the iPhone launcher widget as well as the watch complication? Unknown; check on a paired simulator pair.

### Sources

- [Keeping a widget up to date (reload budget, 40 to 70 per day)](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date)
- [Adding interactivity to widgets and Live Activities](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities)
- [Displaying dynamic dates in widgets](https://developer.apple.com/documentation/widgetkit/displaying-dynamic-dates)
- [Creating accessory widgets and watch complications](https://developer.apple.com/documentation/widgetkit/creating-accessory-widgets-and-watch-complications)
- [WidgetFamily.accessoryCorner](https://developer.apple.com/documentation/widgetkit/widgetfamily/accessorycorner)
- [Increasing the visibility of widgets in Smart Stacks](https://developer.apple.com/documentation/widgetkit/widget-suggestions-in-smart-stacks)
- [RelevanceKit](https://developer.apple.com/documentation/relevancekit)
- [WWDC25 334: What's new in watchOS 26 (transcript index)](https://nonstrict.eu/wwdcindex/wwdc2025/334/)
- [WWDC25 278: What's new in widgets](https://developer.apple.com/videos/play/wwdc2025/278)
- [WWDC26 277: WidgetKit foundations](https://developer.apple.com/videos/play/wwdc2026/277/)
- [WWDC23 10028: Bring widgets to life (notes)](https://wwdcnotes.com/documentation/wwdc23-10028-bring-widgets-to-life/)
- [Forum: AccessoryWidgetBackground with containerBackground on iOS 17](https://developer.apple.com/forums/thread/733200)
- [App Review Guidelines 2.5.16 and 4.4](https://developer.apple.com/app-store/review/guidelines/)
