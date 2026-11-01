# Widgets on Home Screen, Lock Screen and StandBy

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Do later | iPhone, iPad | Medium | [App Intents](app-intents-siri.md), [Stored settings](stored-settings.md), [Presets](presets.md), [Controls](controls.md) | None |

## Executive summary

An athlete puts a "10 × 1:00 EMOM" tile on the Home Screen or Lock Screen and taps it. FIT TMR opens and the workout starts with the usual 3-second lead-in. There is no hunt through the app, the Presets list and the Start button.

People who repeat the same two or three workouts have this problem every session: a lifter with a fixed rest time, a CrossFit athlete with a standard EMOM, a coach who reuses class formats. Saved presets exist today, but only inside the app.

We recommend this feature after App Intents and the shared App Group are in place. The widget only starts a preset. It never shows the running countdown; a [Live Activity](live-activities.md) does that job. The effort is about a week when the widget extension already exists from [Controls](controls.md) or [Live Activities](live-activities.md). If the widget is the first extension, it is more than a week. The open decision: a tap opens the app and starts at once, or opens the preset in setup first.

The largest cost is a new extension and a change to where the app stores presets. Presets must move to a shared App Group store so that the widget can read them. Apple's guidance also warns that a Lock Screen widget must show useful information and not be only a second app icon. Our widget must show the workout itself, not only the FIT TMR logo.

## Design guidance

- **Where it appears.** iPhone and iPad Home Screen (small and medium), Lock Screen (circular, rectangular, inline), StandBy (the small widget, scaled up) and Today View. The person adds it from the widget gallery. They long-press it and choose Edit Widget to pick a preset. The gallery name is "Start a preset"; the description is "Start a saved workout with one tap."
- **Content.** Small: the preset name (one or two lines), the structure in Barlow Condensed digits ("10 × 1:00", "40/20 × 8", "12:00") and the mode word (EMOM, AMRAP, REST, INTERVALS). Medium: up to three presets, each one a separate tap target. Lock Screen rectangular: name plus structure. Circular: the mode symbol plus the round count or minutes. Inline: "EMOM 10 × 1:00".
- **States.**
  - Before start (normal): the preset as above. A tap opens FIT TMR and starts the workout with the 3-second lead-in.
  - No preset chosen yet: show the four mode defaults (medium) or the last used mode (small) with the label "Choose a preset".
  - Preset deleted or renamed in the app: the app reloads the widget. If the chosen preset no longer exists, show "Preset not found" and open setup on tap.
  - Running or paused in the app: the widget does not change. A tap opens the running workout; the app ignores the start request while a workout is locked. Never start a second workout over a running one.
  - Finished: no change. Widgets have no session state.
  - Unavailable: no special state. Widgets work on all supported iPhone and iPad models.
- **Copy.** Short and verb first. New strings go through the String Catalog in all 11 languages. Reuse "Start" and the mode names, which already have reviewed translations. The new strings below are drafts and need a reviewed translation before release:

| English | de | es | fr | it | ja | ko | pt-BR | ru | zh-Hans | zh-Hant |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Start a preset | Vorlage starten | Empezar un preajuste | Lancer un préréglage | Avvia un preset | プリセットを開始 | 프리셋 시작 | Iniciar predefinição | Запустить шаблон | 开始预设 | 開始預設組 |
| Choose a preset | Vorlage wählen | Elige un preajuste | Choisir un préréglage | Scegli un preset | プリセットを選択 | 프리셋 선택 | Escolha uma predefinição | Выберите шаблон | 选择预设 | 選擇預設組 |
| Preset not found | Vorlage nicht gefunden | Preajuste no encontrado | Préréglage introuvable | Preset non trovato | プリセットが見つかりません | 프리셋을 찾을 수 없음 | Predefinição não encontrada | Шаблон не найден | 找不到预设 | 找不到預設組 |

- **Visual language.** Full-colour mode: near-black background `#0B0B0C`, chalk text `#F4F2EE`, orange `#FF6B1A` for work-led modes (EMOM, AMRAP, INTERVALS) and blue `#4DA3FF` for REST. Digits in Barlow Condensed, names in Barlow. Medium widget rows are tall enough to hit with a sweaty thumb (at least 44 points high).
- **Tinted and clear modes.** The system removes colour. Group the digits as the accented part. The mode word must carry the meaning, not the orange or blue colour alone.
- **StandBy and Always On.** Mark the background as removable. In StandBy, make the digits larger; do not add colour or images. On the Always On Lock Screen, use grays with enough contrast.
- **Accessibility.** Each preset is one VoiceOver element: "Leg day, EMOM, 10 rounds of 1 minute, Start" (built with the Foundation duration and plural styles). Text scales with Dynamic Type; do not rasterize text. Use the system cross-fade only, so Reduce Motion needs no extra work.
- **iPhone and iPad.** Same widget. iPad has more Home Screen room; offer small and medium only. Do not add a large size until it adds value. Apple Watch has its own design in [watch complications](watch-complications.md).
- **What not to do.** Do not show a live countdown, a round count or a progress ring for a running workout. Do not show only the app icon. Do not add a Start button that only opens the app (Apple asks for widget buttons that do more than open the app). Do not imply that presets sync between devices.
- **Human Interface Guidelines:** [Widgets](https://developer.apple.com/design/human-interface-guidelines/widgets).

## Background

### What this feature enables

- A lifter trains five days a week with the same Rest mode setup of 2:30. Between work and the gym, they add a small widget with that preset. In the locker room they unlock the phone and tap the widget. The rest timer is ready before they chalk up.
- A CrossFit athlete has a Lock Screen rectangular widget with "EMOM 12 × 1:00". At the rig, they wake the phone and tap the widget. FIT TMR opens and counts 3, 2, 1.
- A coach puts a medium widget on an iPad that stands near the whiteboard. It shows the three class formats of the week. The coach taps the format for the class.

**How the Apple technology works.** A *widget* is a small view that the system draws on the Home Screen, the Lock Screen, in StandBy (an iPhone on a charger, turned sideways) and in Today View. The app does not run while the widget shows. A separate small program, the *widget extension*, gives the system a *timeline*: a list of entries, each with a date and the data to draw. The system draws each entry at its time and asks for a new timeline a limited number of times each day. *Families* set the size and place: small and medium on the Home Screen; circular, rectangular and inline on the Lock Screen. A tap opens the app at a link that the widget gives. A widget button can also run a small action without opening the app. A *configurable* widget lets the person choose, for example, one preset for each widget. An *App Group* is a shared storage area that lets the extension read the app's saved data.

### How other apps do it

- **Intervals Pro (interval timer).** Its App Store page lists "Home Screen Widgets to quickly launch timers". Version 2026.10 added "new lock screen widgets to quickly launch your favorite timer." *What works:* it is the same job as ours, one tap to a saved timer, and it reaches the Lock Screen too. *Copy:* a launcher per saved timer on both the Home Screen and the Lock Screen. *Avoid:* the public page does not show what the widget displays; we must show the workout structure, not only a name.
- **Streaks (habit tracker).** Its App Store page offers Home Screen widgets, a widget that "allows you to quickly view and complete your tasks", extra-large widgets on iPhone and iPad, and a filter to "limit [the Tasks widget] to a single category". Paused tasks are hidden from widgets. *What works:* the widget shows the person's own items, and each one is a direct action. *Copy:* let each widget show a chosen subset (our configurable preset). Hide items that cannot run now. *Avoid:* the extra-large size; FIT TMR has at most a few presets to show.
- **Gentler Streak (fitness).** 9to5Mac reports Home Screen widgets for iPhone and iPad: one large overview and one widget for each body metric. They refresh every morning with data from the night. *What works:* the widget updates on a fixed, honest schedule and does not pretend to be live. *Copy:* a predictable timeline. Our presets change only when the person edits them, so the app reloads the widget then and never on a timer.
- **IntervalTimer Duo (interval timer).** Its App Store page shows saved presets and a Live Activity on the Lock Screen and in the Dynamic Island for the running timer. The page does not list a Home Screen widget. *What works:* the running timer lives in a Live Activity, not in a widget. *Copy:* the same split: widgets start a workout; the Live Activity shows it. Its release notes also list a fix for a Live Activity that froze mid-session, which shows the risk of live displays outside the app.
- **Apple sample "Emoji Rangers".** Apple's sample code shows interactive widgets with buttons, Lock Screen families and relevance for the Smart Stack. *Copy:* the code structure for the extension and the accessory families.

**Lessons for FIT TMR**

- Show the workout (name and structure), not a logo. A tap starts that exact workout.
- Keep the countdown out of widgets. A Live Activity owns the running state.
- Reload only when presets change; do not use a refresh schedule.
- One widget, one chosen preset, with a medium size for up to three presets.

### Why we would do it

- Presets are one tap from the Home Screen, the Lock Screen and StandBy.
- It uses the presets that already exist on iPhone and iPad.
- The Lock Screen widget code also serves the [watch complications](watch-complications.md).
- The widget uses the same actions as [App Intents](app-intents-siri.md).

### Why we might not

- Presets are in the app's private settings store, not in an App Group. The widget cannot read them until the store moves (see [stored settings](stored-settings.md)).
- A widget extension is a new target with its own signing, tests and review notes.
- A countdown in a widget is wrong for this app. The extension does not run while the widget shows. A system date text can count down without reloads, but it cannot show a pause, a round change or the preparation phase, and it cannot play a cue. Reloads have a budget of about 40 to 70 for each day, with entries at least about 5 minutes apart. The timer session is in the app process, so the widget cannot read it. A [Live Activity](live-activities.md) is made for this.
- Apple's guidance says a Lock Screen widget must not be only another way to open the app. A launcher must show useful content to be worth the space.

### How it fits FIT TMR today

- Presets are modelled in `FitnessTimer/Domain/WorkoutPreset.swift`, managed by `FitnessTimer/Persistence/WorkoutLibrary.swift` and stored by `UserDefaultsWorkoutStore` in `FitnessTimer/Persistence/WorkoutStore.swift`, which uses `UserDefaults.standard`. An extension cannot read that store.
- `WorkoutConfiguration.defaults(for:)` in `FitnessTimer/Domain/WorkoutConfiguration.swift` gives the four mode defaults that a first version can launch.
- `TimerSession.isLocked` in `FitnessTimer/Timing/TimerSession.swift` is true while a workout runs or is paused. `TimerSession.start(_:)` already returns early when it is locked.
- The app has no extension, no App Group, no URL scheme and no App Intents. `Configuration/FitnessTimer-Info.plist` has no `CFBundleURLTypes`.

## Technical plan

### Changes to this repository

- Widget extension target and App Group: as listed in [controls](controls.md) and [Live Activities](live-activities.md) (`FitnessTimerWidgets`, checked-in entitlements files under `Configuration/`, `group.dev.aquilon.fitnesstimer`). All these features share them.
- `FitnessTimer/Domain/WorkoutLaunchURL.swift` (new): pure encoder and parser between `WorkoutConfiguration` and a URL such as `fittmr://start?mode=emom&work=60&rest=0&rounds=10`. Parsing calls the throwing initializer.
- `Configuration/FitnessTimer-Info.plist`: `CFBundleURLTypes` with scheme `fittmr`. Add the same to `Configuration/FitnessTimerWatch-Info.plist` for [watch complications](watch-complications.md).
- `FitnessTimer/App/FitnessTimerApp.swift`: `.onOpenURL` that parses the URL and calls `session.start(_:)` when `session.isLocked` is false; otherwise show the existing running screen.
- Presets: reuse `WorkoutStore` and `WorkoutLibrary`. Do not add a second store.
- `FitnessTimerWidgets/PresetLauncherWidget.swift` (new): `AppIntentConfiguration` with `SelectPresetIntent` (new, `WidgetConfigurationIntent`) whose parameter is `WorkoutPresetEntity` (new, `AppEntity`). Use `TimelineReloadPolicy.never` and reload from the app with `WidgetCenter.shared.reloadTimelines(ofKind:)` when presets change. Families: `systemSmall`, `systemMedium`, `accessoryCircular`, `accessoryRectangular`, `accessoryInline`. Use `Link` or `.widgetURL(_:)` for the tap. Add `containerBackground(for: .widget)`; without it iOS 17 and later shows "Please adopt containerBackground API".
- `FitnessTimerWidgets/PresetTimelineProvider.swift` (new): `AppIntentTimelineProvider`; shared with the watch extension.
- `FitnessTimerWidgets/WidgetPreviews.swift` (new): `#Preview(as: .systemSmall)` with `InMemoryWorkoutStore`; previews must not touch the real store.
- `FitnessTimer/Resources/Localizable.xcstrings`: the strings in Design guidance, with reviewed translations for every language.

### Steps

1. RED: `FitnessTimerTests/WorkoutLaunchURLTests.swift` (new). Assert that encoding an Intervals configuration and parsing it back gives an equal `WorkoutConfiguration`, and that `work=0` for EMOM throws `ConfigurationError.invalidDuration`. GREEN: implement the encoder and parser. REFACTOR: none.
2. RED: a test that a start from a URL is ignored while `isLocked` is true. `TimerSession.start(_:)` already guards this, so write the test against the app-level handler in `FitnessTimerTests/LaunchURLHandlerTests.swift` (new) with a session from `FitnessTimerTests/SessionFixture.swift`.
3. Move the store to the App Group (see [stored settings](stored-settings.md)); its tests cover the data.
4. Add the extension target and `WidgetBundle` in `FitnessTimer.xcodeproj/project.pbxproj`. Bootstrap needs no tests.
5. Add the launcher widget for mode defaults first. Add presets after the store moves. RED: a unit test that the timeline provider returns "Preset not found" content for a deleted preset ID.

### Verification

- `swiftformat --lint .`, `swiftlint lint --strict`, `Scripts/verify.sh`.
- iOS simulator: add small and medium widgets; tap a preset; the app opens and starts. Lock Screen: add circular, rectangular and inline widgets. Tap a widget during a running workout; the running workout stays.
- Tinted and clear Home Screen modes: check the widget with `widgetAccentedRenderingMode`.
- Run the widget in German, Russian and Japanese to check long names and non-Latin text.
- Cannot verify on simulator: real reload budget, StandBy on a charger. Report device checks separately.

## Research

### Platform availability

- Interactive widgets (`Button(intent:)`, `Toggle(isOn:intent:)`): iOS 17 and later; accessory circular and rectangular widgets are interactive on iPhone and iPad only.
- `containerBackground(for: .widget)`, `contentMarginsDisabled()`, `widgetContentMargins`: iOS 17, watchOS 10 and later.
- WWDC26 session 277 presents configuration through App Intents and dynamic styling (full colour, tinted and clear modes, `widgetAccentedRenderingMode`) as the base. The only new item for iOS, iPadOS and macOS 27 is the `systemExtraLargePortrait` family (also visionOS 26).
- Apple states that a widget `Button(intent:)` should do more than open the app. Use a link for a launcher.

### Entitlements, capabilities and Info.plist keys

- App Groups on the app and the extension.
- `CFBundleURLTypes` for the `fittmr` scheme in the app Info.plist.

### App Review and policy notes

- Guideline 2.5.16: widgets must relate to the app's content and function.
- Guideline 4.4: disclose extensions; no ads or purchases in them.
- Product policy: no background timing, no phone/watch synchronization. Presets in the App Group are per device; do not describe them as synced.

### Open questions

- Should a tap start the workout at once, or open the preset in setup? Starting at once matches the person's intent and the 3-second lead-in gives time to cancel. Decide with the designer.
- Should the launcher use the `fittmr` URL scheme or an `OpenIntent` with `URLRepresentableIntent`? The URL scheme is simpler and testable as a pure function.
- Which preset shows by default in a new widget: the most recent, or the first in the list? `WorkoutLibrary` does not record use dates today.

### Sources

- [Keeping a widget up to date (reload budget, 40 to 70 per day)](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date)
- [Adding interactivity to widgets and Live Activities](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities)
- [Displaying dynamic dates in widgets](https://developer.apple.com/documentation/widgetkit/displaying-dynamic-dates)
- [Creating a widget extension](https://developer.apple.com/documentation/widgetkit/creating-a-widget-extension)
- [HIG: Widgets](https://developer.apple.com/design/human-interface-guidelines/widgets)
- [WWDC25 278: What's new in widgets](https://developer.apple.com/videos/play/wwdc2025/278)
- [WWDC26 277: WidgetKit foundations](https://developer.apple.com/videos/play/wwdc2026/277/)
- [WWDC23 10028: Bring widgets to life (notes)](https://wwdcnotes.com/documentation/wwdc23-10028-bring-widgets-to-life/)
- [Apple sample: Emoji Rangers](https://developer.apple.com/documentation/widgetkit/emoji-rangers-supporting-live-activities-interactivity-and-animations)
- [Apple sample: Backyard Birds](https://github.com/apple/sample-backyard-birds)
- [Intervals Pro on the App Store](https://apps.apple.com/us/app/interval-timer-intervals-pro/id957586938)
- [Streaks on the App Store](https://apps.apple.com/us/app/streaks/id963034692)
- [9to5Mac: Gentler Streak new widgets](https://9to5mac.com/2025/02/14/gentler-streak-new-widgets/)
- [IntervalTimer Duo on the App Store](https://apps.apple.com/ph/app/intervaltimer-duo/id6753626424)
- [App Review Guidelines 2.5.16 and 4.4](https://developer.apple.com/app-store/review/guidelines/)
