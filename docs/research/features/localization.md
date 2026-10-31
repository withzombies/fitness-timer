# Localization

Localization gives FIT TMR translated text, locale-aware numbers and right-to-left layout. The app has no String Catalog, no `.lproj` folder and no `String(localized:)` call today. About 93 English literals live in SwiftUI views and about 28 in `accessibilityLabel`/`accessibilityValue` calls. Domain types return plain `String` values. Recommendation: **Do later**. Translate after the string count stabilizes. Do the String Catalog and accessibility-identifier groundwork now, because it is cheap and reduces later churn. No entitlement is needed.

## Implemented (Spanish)

Status: Spanish complete on 2026-10-31, merged into `main`. `Scripts/tests/test_source_strings.py` (added at merge) fails when a user-facing literal has no catalog key. On narrow phones the setup screen moves the cue buttons beside START when the mode labels fill the header, and START may scale its label to stay on one line. Nine more languages followed; see the next section.

- One `FitnessTimer/Resources/Localizable.xcstrings` serves the iOS app, the watch app and `swift test`.
  `Package.swift` sets `defaultLocalization: "en"` and processes the catalog; `swift test` compiles it on macOS
  (open question answered: yes). `Configuration/Shared.xcconfig` sets `SWIFT_EMIT_LOC_STRINGS`,
  `LOCALIZED_STRING_SWIFTUI_SUPPORT` and `LOCALIZATION_PREFERS_STRING_CATALOGS`. The native project has development
  region `en` and lists `es` in its known regions. `STRING_CATALOG_GENERATE_SYMBOLS` is not set: it only covers manually managed
  keys, and every key here is extracted from source.
- Both targets extract into the one catalog without conflicts (open question answered). A command-line build
  does not write the catalog back; compare the `.stringsdata` files in DerivedData with the catalog after you add
  strings. `Scripts/tests/test_string_catalog.py` checks that every entry has a reviewed `es` value with the same
  format specifiers.
- Domain text is `LocalizedStringResource` with `bundle: .catalog` (the app bundle, or `Bundle.module` under
  SwiftPM). `String(localized:bundle:locale:)` does not select the language from `locale`; a resource with its
  `locale` set does, so tests resolve resources in `en` and `es` explicitly.
- `WorkoutMode.title` stays a resource: EMOM and AMRAP are marked "do not translate"; REST and INTERVALS translate.
- The clock uses `Duration.TimeFormatStyle` (`.minuteSecond`, `.hourMinuteSecond` from one hour) with the
  `latn` numbering system, so digits stay ASCII for Barlow and match the earlier hand-built text. VoiceOver values
  use `Duration.UnitsFormatStyle` with `.wide` width. UI tests now expect "42 seconds", not "0:42".
- Plurals: "%lld rounds", "%lld rounds +", and the preset name length messages use plural variants.
- UI tests pin English through `XCUIApplication.withCleanStore()`; `SpanishLocalizationTests` and
  `WatchSpanishLocalizationTests` run in `es_ES`.
- The Spanish App Store listing is `Marketing/AppStore/listing-es.md`; the Spanish screenshots are in
  `Marketing/AppStore/es/`.

## Language selection (top App Store languages)

Status: complete on 2026-10-31, merged into `main`. Both apps ship German, French, Italian, Brazilian Portuguese,
Russian, Japanese, Korean, and Simplified and Traditional Chinese, besides English and Spanish, with App Store
listing copy for each (`Scripts/store_listings.py`).

- `Scripts/tests/test_string_catalog.py` takes the languages from the project's `knownRegions` and requires a
  reviewed translation and each language's CLDR plural forms for every entry.
- `LanguageLayoutTests`, `WatchLanguageLayoutTests` and `LongTextLayoutTests` run German, Russian, Japanese and
  double-length strings on iPhone and Apple Watch. Barlow has no Cyrillic or CJK glyphs; the system fallback font
  renders those cleanly in the reviewed screenshots.
- Found and fixed while testing: the watch title wrapped to two lines in Brazilian Portuguese, Russian and Japanese
  and now uses the short word for "timer", as Spanish and French do. The preset Start button and the setup START
  title no longer wrap or truncate with long text.
- App Store screenshots exist for every language: `Scripts/store_screenshots.sh` runs the store tests once per
  language (`STORE_LANGUAGE`) and frames the captures with translated captions from `Scripts/store_captions.py`.
  English keeps `Marketing/AppStore/<slot>/`; other languages use `Marketing/AppStore/<language>/<slot>/`.
- Translation review (2026-10-31): a native Russian speaker found literal translations («Работа», a job, for the
  exercise work phase). One reviewer per language then rechecked every app string, listing and caption against
  same-language fitness apps, coaching sites and Apple's localized terms; the glossaries, changes, sources and open
  concerns are in `plans/archive/translation-review/context.md`. "Done" is now three entries (button, finish word,
  finished round), because the three uses need different words or gender in several languages.
- Not verified: native-speaker review of languages other than Russian, and VoiceOver in each language on hardware.

Rule: rank App Store languages by the market they open, with consumer spend first and iOS downloads second, and
take the top ten. Then add Russian because the task asks for it when it is not in the top ten.

| Rank | Language | Code | Storefronts and evidence |
| --- | --- | --- | --- |
| 1 | English | `en` | United States (about 37% of spend, 22.5% of iOS downloads), United Kingdom, Canada, Australia. Done. |
| 2 | Chinese (Simplified) | `zh-Hans` | China, second in spend (about 17%) and iOS downloads (13.8%); also Singapore and Malaysia. |
| 3 | Japanese | `ja` | Japan, third in spend (about 9%) and iOS downloads (4.7%). |
| 4 | Korean | `ko` | South Korea, about 5% of spend. |
| 5 | German | `de` | Germany (about 3.5% of spend, 2.9% of iOS downloads), Austria, Switzerland. |
| 6 | Chinese (Traditional) | `zh-Hant` | Taiwan (about 2.5% of spend) and Hong Kong. |
| 7 | French | `fr` | France (about 2% of spend, 2.8% of iOS downloads), French Canada, Belgium, Switzerland. |
| 8 | Portuguese (Brazil) | `pt-BR` | Brazil, about 1.8% of spend and fourth in iOS downloads (4.5%, +18%). |
| 9 | Spanish | `es` | Mexico, Spain and Latin America. Done. |
| 10 | Italian | `it` | Italy; the next European market by spend after France. |
| + | Russian | `ru` | Russia is seventh in iOS downloads (3.6%) but not in the top ten by spend; added on request. |

Not chosen: Dutch (small storefront, high English reading), Vietnamese and Indonesian (many downloads, low spend),
Hindi (India storefront reads English), Turkish, Polish and Arabic (each about half a percent; Arabic also needs a
right-to-left review).

Limits of the evidence: the spend shares mix iOS and Google Play except for China, and the sources disagree by about
one percentage point. The order of the US, China and Japan is consistent in every source. Listing in mainland China
needs an ICP filing number in App Store Connect; the Simplified Chinese localization does not remove that step.
Russian App Store payments are limited for developers outside Russia; a free app is not affected.

Sources for the selection:

- [App Store localizations (App Store Connect Help)](https://developer.apple.com/help/app-store-connect/reference/app-information/app-store-localizations): the 50 App Store languages and locale codes.
- [App Store ecosystem reaches $1.4 trillion (Apple Newsroom, June 2026)](https://www.apple.com/newsroom/2026/06/app-store-ecosystem-reaches-1-point-4-trillion-usd-as-developers-thrive-globally/): 2025 billings and sales; China, the US and Europe are the largest regions.
- [App downloads by country 2025 (AppTweak)](https://www.apptweak.com/en/reports/app-downloads-by-country): iOS downloads, Nov 2024 to Nov 2025: US, China, Japan, Brazil, UK, India, Russia, Germany, Vietnam, France.
- [The 12 highest-revenue app store markets (LocalizeListings)](https://localizelistings.com/blog/12-highest-revenue-app-store-markets): 2025 consumer spend shares from data.ai/Sensor Tower, Statista and AppMagic.
- [Language plural rules (Unicode CLDR)](https://www.unicode.org/cldr/charts/latest/supplemental/language_plural_rules.html): the cardinal plural categories that the catalog test checks.

## What

- One `Localizable.xcstrings` String Catalog under `FitnessTimer/Resources` (new). That folder is compiled into the iOS and watchOS targets, so one catalog serves both apps.
- SwiftUI literals stay as they are. `Text("...")`, `Button("...")` and `LabeledContent("...")` take `LocalizedStringKey`, and Xcode extracts them at build time.
- Domain strings move from `String` to `LocalizedStringResource`. The type is `Sendable`, so `TimerReadout`, `WorkoutMode` and `ConfigurationError` stay pure value types. Lookup happens when a view resolves the resource.
- Plurals use String Catalog "Vary by Plural" variants. `^[\(rounds) round](inflect: true)` is an option only for languages that `InflectionRule.canInflect(language:)` reports as supported.
- The large clock keeps `ClockText.compact(seconds:)`. Digits stay ASCII. Progress already uses `.formatted(.percent...)`, which is locale-aware.
- Right-to-left layout comes from SwiftUI for free. SF Symbols ship right-to-left variants; `plus`, `minus`, `play.fill`, `pause.fill` and `speaker.wave.2.fill` need no custom work.
- First language set: Spanish, German, French, Portuguese (Brazil), Japanese.

## Why

- Apple reported 2025 App Store billings of $562B in China, $453B in the US, $184B in Europe and $52B in Japan. AppTweak counted the US first in 2025 App Store downloads, with Brazil, Indonesia and Mexico at 4 to 8 percent each.
- Seconds Pro, the leading interval timer, ships ten languages. "Interval Timer - Tabata Timer" ships English only. Localization is a visible differentiator in this category.
- Xcode 27 can generate translations with a coding agent from the String Catalog editor. The cost of a first translation pass is now low.
- `LocalizedStringResource` is also the type App Intents needs for `AppEnum` display names and App Shortcut phrases (see `app-intents-siri.md`).
- VoiceOver reads `accessibilityLabel` text in the device language. Localized labels make the spoken cues in `haptics-spoken-cues.md` usable outside English.

## Why not

- Every new UI string later needs five translations. Translate once the feature set is stable.
- Unit tests in `FitnessTimerTests/TimerReadoutTests.swift`, `WorkoutPresentationTests.swift` and `WorkoutConfigurationTests.swift` assert English strings. They need a bundle- or locale-aware comparison.
- Barlow covers Latin and Latin Extended only. `fc-query` on `Barlow-Regular.ttf` lists Latin languages plus Vietnamese; it lists no `ja`, `ru`, `el` or `ar`. Japanese text falls back to the system font mid-screen. Only the ASCII clock digits stay in Barlow Condensed.
- German and Finnish words are 30 percent longer than English on average. "Reset", "Resume" and the mode subtitles need layout checks at the largest Dynamic Type sizes.
- The Translation framework (iOS 18+) translates text at run time on device. It downloads language packs, does not run in the simulator and gives unreviewed output. It is for user content, not UI strings. Do not use it here.
- App Store metadata, screenshots, README and `Marketing/AppStore/listing.md` must be produced per locale.

## How

### Changes to this repository

- `FitnessTimer/Resources/Localizable.xcstrings` (new). Keep the default table name.
- `FitnessTimer/Resources/AppShortcuts.xcstrings` (new, only with App Intents). Apple DTS states App Shortcut phrases extract into a catalog named `AppShortcuts`.
- `FitnessTimer.xcodeproj/project.pbxproj`: add `SWIFT_EMIT_LOC_STRINGS = YES` and `LOCALIZED_STRING_SWIFTUI_SUPPORT = YES` to base settings if the native project does not already set them (Unknown; check the effective build settings). Add a shared scheme such as `FitnessTimerDE`; configure German language and Germany region in its Run action and test plan. The project development region is `en`.
- `Package.swift`: add the catalog to `resources` and set `defaultLocalization: "en"` so `swift test` resolves domain strings (Unknown; verify that `swift test` compiles `.xcstrings`).
- `FitnessTimer/Domain/TimerReadout.swift`: `countdownPrompt` becomes `LocalizedStringResource?`. Pass `bundle: #bundle` so the same source works in the app and in the package module.
- `FitnessTimer/Domain/WorkoutConfiguration.swift`: `WorkoutMode.subtitle` and `ConfigurationError.errorDescription` use `String(localized:)`. Keep `title` ("EMOM", "AMRAP") unlocalized and say so in a comment.
- `FitnessTimer/Domain/WorkoutDraft.swift`: `summary` stays symbolic ("\(rounds) × \(work)"). `ClockText` stays ASCII.
- `FitnessTimer/Features/RunningWorkoutView.swift`: "\(...) elapsed" and "AMRAP · … cap" become `Text` interpolations with a `comment:`. `FitnessTimer/Features/FoldedSessionSummary.swift`: "Round \(round) of \(rounds)" gets a plural variant.
- `FitnessTimerUITests/LayoutTests.swift` line 83 and `FitnessTimerWatchUITests/*.swift` compare `timer.phase` values to English text. Keep identifiers; move the English expectations behind a helper that reads the expected string from the app bundle, or run those tests only in the `en` scheme.
- `Scripts/store_screenshots.sh`: accept a locale argument and pass `-AppleLanguages (xx) -AppleLocale xx_YY` to `StoreScreenshotTests`; write into `Marketing/AppStore/<locale>/` (new folders).
- `README.md` and `Marketing/AppStore/listing.md`: state the supported languages.
- No entitlement, App Group or Info.plist key is required. Xcode derives the known regions from the catalog.

### Steps

1. RED: add `FitnessTimerTests/LocalizationTests.swift` (new). Assert that `TimerReadout(...).countdownPrompt?.key == "Next round in"` and that `String(localized: resource)` with `resource.locale = Locale(identifier: "en")` equals "Next round in". The test does not compile. GREEN: change the property type and add the catalog. REFACTOR: update `TimerReadoutTests.swift` to compare keys.
2. RED: assert that `ConfigurationError.invalidRounds.errorDescription` resolved in `de` differs from the English text. GREEN: add the German translation. Keep the existing English assertions by resolving through `Locale(identifier: "en")`.
3. RED: assert that `ClockText.compact(seconds: 75)` equals "1:15" under `Locale(identifier: "ar_EG")`. It passes without change; keep it as a guard against a future switch to `Duration.formatted`.
4. Build once. Review the catalog in Xcode. Mark "EMOM", "AMRAP", "FIT TMR" and the Barlow font names as "Do not translate" in a `TRANSLATION.md` (new) referenced from `AGENTS.md`.
5. Run "Generate Translations" for `es`, `de`, `fr`, `pt-BR`, `ja`. Entries get the "Machine Translated" state. Send the exported `.xcloc` to a native reader before release.
6. RED: a UI test that launches with `-AppleLanguages (de)` and asserts `timer.start` is hittable at `UIContentSizeCategory.accessibilityExtraExtraExtraLarge`. GREEN: fix clipped buttons with `ViewThatFits` or extra lines, not `minimumScaleFactor`.

### Verification

- `swiftformat --lint .`, `swiftlint lint --strict`, `Scripts/verify.sh`, and `swift test` on macOS.
- Run the Xcode scheme with App Language "Double-Length Pseudolanguage", "Accented Pseudolanguage", "Bounded String Pseudolanguage" and "Right-to-Left Pseudolanguage". Check the stepper, mode cards and fold summary on iPhone, iPad and watch. These options work only when Xcode launches the app.
- Run with `-AppleLanguages (ja)`. Confirm kana and kanji render in the system fallback font and the clock stays in Barlow Condensed.
- Run with `-AppleLanguages (ar)`. The HIG says to reverse progress direction, not digits. Check the progress bar and the clock.
- VoiceOver on a physical iPhone and Apple Watch in German. Simulator VoiceOver output is not proof.
- App Store Connect: add each locale, upload per-locale screenshots and copy. Screenshots default to the primary language until uploaded.

## Research

### Platform availability

- String Catalogs: Xcode 15+, deployed to any OS. `LocalizedStringResource`: iOS 16, watchOS 9. `#bundle` macro and generated symbols: Xcode 26. Agent translations and the "Generate Translations" button: Xcode 27 with a configured coding agent. Minimum iOS/watchOS 26 covers all run-time APIs.
- `LOCALIZED_STRING_SWIFTUI_SUPPORT` extracts only `Text()` literals unless `SWIFT_EMIT_LOC_STRINGS` is also on. `STRING_CATALOG_GENERATE_SYMBOLS` creates symbols for manually managed keys only.

### Entitlements, capabilities and Info.plist keys

- None. `CFBundleLocalizations` is not required when the project lists the regions. Localize the checked-in app Info.plist strings with `InfoPlist.xcstrings` only if display names change per locale.

### App Review and policy notes

- No review rule requires localization. Machine translations without native review are a quality risk, not a rejection cause.

### Comparable implementations

- Seconds Pro Interval Timer (Runloop): ten App Store languages including Japanese, Portuguese and Simplified Chinese. https://apps.apple.com/us/app/seconds-pro-interval-timer/id363978811
- Ice Cubes (open source SwiftUI Mastodon client): one `Localizable.xcstrings` under `IceCubesApp/Resources/Localization`, no `.lproj` folders. https://github.com/Dimillian/IceCubesApp/tree/main/IceCubesApp/Resources/Localization
- Interval Timer - Tabata Timer (NEO PIXEL LABS): English only, a top-ranked competitor with no localization. https://apps.apple.com/us/app/interval-timer-hiit-workouts/id406473568

### Open questions

- Does `swift test` on macOS compile `.xcstrings` from `Package.swift` resources? Unknown; run it.
- Do both app targets write watch-only keys into the shared catalog without conflicts? Unknown; build both and inspect the catalog.
- Can the selected scheme language use a pseudolanguage? Confirm in the native scheme editor.
- Which languages does `InflectionRule.canInflect(language:)` support on iOS 26? Check at run time before using `inflect: true`.

### Sources

- [Localizing and varying text with a string catalog (Apple)](https://developer.apple.com/documentation/xcode/localizing-and-varying-text-with-a-string-catalog)
- [Localizing your app using agents (Apple, Xcode 27)](https://developer.apple.com/documentation/xcode/localizing-your-app-using-agents)
- [Preparing your app's text for translation (Apple)](https://developer.apple.com/documentation/xcode/preparing-your-apps-text-for-translation)
- [Testing localizations when running your app (Apple)](https://developer.apple.com/documentation/xcode/testing-localizations-when-running-your-app)
- [Build settings reference (Apple)](https://developer.apple.com/documentation/xcode/build-settings-reference)
- [LocalizedStringResource (Apple)](https://developer.apple.com/documentation/foundation/localizedstringresource)
- [Duration.TimeFormatStyle (Apple)](https://developer.apple.com/documentation/swift/duration/timeformatstyle)
- [HIG: Right to left (Apple)](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- [WWDC23 Discover String Catalogs, notes](https://wwdcnotes.com/documentation/wwdc23-10155-discover-string-catalogs/)
- [WWDC25 Code-along: Explore localization with Xcode, notes](https://wwdcnotes.com/documentation/wwdc25-225-codealong-explore-localization-with-xcode/)
- [WWDC26 Translate your app using agents in Xcode, transcript](https://nonstrict.eu/wwdcindex/wwdc2026/213/)
- [WWDC23 Unlock the power of grammatical agreement, notes](https://wwdcnotes.com/documentation/wwdc23-10153-unlock-the-power-of-grammatical-agreement/)
- [App Shortcuts phrase localization, Apple DTS forum answer](https://developer.apple.com/forums/thread/768900)
- [Localize App Store information (App Store Connect Help)](https://developer.apple.com/help/app-store-connect/manage-app-information/localize-app-store-information)
- [fastlane deliver: per-locale metadata and screenshots](https://docs.fastlane.tools/actions/deliver/)
- [Pseudolanguages in Xcode schemes (Sarunw)](https://sarunw.com/posts/how-to-test-ui-layout-for-different-languages-with-pseudolanguages/)
- [Apple App Store ecosystem 2025 by region (AppleInsider)](https://appleinsider.com/articles/26/06/04/app-store-ecosystem-surges-to-14-trillion-globally-in-2025-from-a-certain-point-of-view)
- [App downloads by country 2025 (AppTweak)](https://www.apptweak.com/en/reports/app-downloads-by-country)
- [Barlow subsets: latin, latin-ext, vietnamese (Fontsource)](https://fontsource.org/fonts/barlow/about)
- [Apple Translation framework on device (Blake Crosley)](https://blakecrosley.com/blog/apple-translation-framework-on-device)
