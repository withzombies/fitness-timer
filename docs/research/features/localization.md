# Localization

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Done 2026-10-31 | Do | iPhone, iPad, Apple Watch | — | None | None |

## Executive summary

An athlete who does not read English can now set up and run a workout in their own language, on iPhone, iPad and Apple Watch. Times and counts read naturally ("1 ronda", "2 rondas"), and VoiceOver speaks durations in words.

Before this work, every label, button and VoiceOver text was English, and the App Store listing reached English markets only. People outside English-speaking markets could not use the setup screen with confidence.

The work is done. FIT TMR ships in 11 languages: English, Spanish, German, French, Italian, Brazilian Portuguese, Russian, Japanese, Korean, and Simplified and Traditional Chinese. Each language has an App Store listing and App Store screenshots. The languages were chosen by the size of the App Store market they open, plus Russian on request. A native Russian speaker found literal translations, so a reviewer then rechecked every language against fitness apps and Apple's own terms in that language.

The open follow-up is a review by a native speaker for each language other than Russian, and a VoiceOver check on real devices in each language. The lasting cost is that every new text in the app needs a reviewed translation in all 11 languages before it ships.

## Design guidance

- **Where it appears.** Everywhere. The app follows the device language, or the per-app language in Settings. There is no in-app language switch.
- **Words to use.** Use the glossary that the review fixed. Core words in each language:

  | English | de | es | fr | it | pt-BR | ru | ja | ko | zh-Hans | zh-Hant |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | Start | Start | Empezar | Démarrer | Avvia | Iniciar | Старт | スタート | 시작 | 开始 | 開始 |
  | Get ready | Bereit machen | Prepárate | Préparez-vous | Preparati | Prepare-se | Приготовьтесь | 準備 | 준비 | 准备 | 準備 |
  | Work | Belastung | Trabajo | Effort | Lavoro | Esforço | Нагрузка | 運動 | 운동 | 训练 | 訓練 |
  | Rest | Erholung | Descanso | Repos | Recupero | Descanso | Отдых | 休憩 | 휴식 | 休息 | 休息 |
  | Paused | Pausiert | En pausa | En pause | In pausa | Pausado | Пауза | 一時停止中 | 일시 정지됨 | 已暂停 | 已暫停 |
  | Done (finish) | Fertig | ¡Listo! | Fini | Fine | Fim | Финиш | 完了 | 완료 | 完成 | 完成 |

  Keep "FIT TMR", "EMOM" and "AMRAP" in English in every language; boxes in these markets use them untranslated. "REST" and "INTERVALS" are translated.
- **Tone.** Short, verb first, in gym words. Each language has a fixed register: Spanish tú, German du, French vous, Italian tu, Portuguese você, Russian formal вы, Japanese and Korean follow Apple's UI style, and Chinese uses Apple's neutral UI style. The full glossary per language is in `plans/archive/translation-review/context.md`.
- **One meaning, one entry.** If one English word has two meanings, give each its own catalog entry. "Done" is three entries (the button, the big finish word, a finished round) because several languages need different words or gender.
- **Long text.** German and French are often much longer than English; "INTERVALLES" visibly shrinks in the French mode picker. Every button title must stay on one line, and START may scale its label to fit. Test new screens with German, Russian, Japanese and the double-length pseudolanguage.
- **Fonts.** Barlow covers Latin letters only. Cyrillic, Japanese, Korean and Chinese text uses the system font. The large clock always uses ASCII digits in Barlow Condensed, so it looks the same in every language.
- **Visual language.** No change by language: near-black `#0B0B0C`, chalk `#F4F2EE`, orange `#FF6B1A` for work, blue `#4DA3FF` for rest. Never put text inside an image or an icon.
- **Accessibility.** VoiceOver labels, values and hints are translated too. VoiceOver reads times in words ("1 minuto y 30 segundos"), not as "1:30". Counts use each language's plural forms (Russian "1 раунд", "2 раунда", "5 раундов").
- **iPhone, iPad and Apple Watch.** All three use the same catalog. The watch has less width: its title uses the short word for "timer" in Spanish, French, Brazilian Portuguese, Russian and Japanese, because the long word wrapped to two lines.
- **What not to do.**
  - Do not ship machine translation without review.
  - Do not build sentences from fragments or plain `String` values; the source-string check cannot see them, and word order differs (German reorders "Every 1 minute for 10 rounds").
  - Do not use one key for two meanings.
  - Do not translate the clock digits or reverse them.
  - Do not add a language without a reviewed translation for every entry and its plural forms.
- **Human Interface Guidelines:** [Writing](https://developer.apple.com/design/human-interface-guidelines/writing) and, for any future Arabic or Hebrew support, [Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left).

## Background

### What this feature enables

- **A box in Madrid.** A coach sets an EMOM in Spanish. The screen says "Ronda 3 de 10" and "Siguiente ronda en", and the App Store page was in Spanish when they found the app.
- **A home athlete in Tokyo.** The setup, the phase names and the store screenshots are in Japanese. The clock digits look the same as in English.
- **A blind athlete in Berlin.** VoiceOver says "Belastung" and reads the time left in German words, with the right plural form.

**The Apple technology, in plain words.** A String Catalog is one file that holds every text in the app and its translation in each language. Xcode collects the English texts from the code when it builds. Each language can give different forms for counts ("1 round", "2 rounds"), following the Unicode CLDR plural rules; Russian has more forms than English. Foundation formats times and numbers for each language. The App Store listing and screenshots are translated separately in App Store Connect.

### How other apps do it

- **Seconds Pro Interval Timer (Runloop).** The App Store page lists ten languages: English, French, German, Japanese, Portuguese, Russian, Simplified Chinese, Spanish, Swedish and Traditional Chinese. *Works:* wide coverage, including Asian languages. *Copy:* the reach into Japan and China. FIT TMR covers the same set except Swedish, and adds Italian and Korean.
- **SmartWOD Timer.** The App Store page lists English, French, German, Italian, Portuguese, Russian, Spanish and Ukrainian. *Works:* the main European gym markets. *Avoid:* no Japanese, Korean or Chinese, which are large App Store markets by spend.
- **Interval Timer - Tabata Timer (NEO PIXEL LABS) and PushPress Workout Timer.** Both App Store pages list English only. *Lesson:* many timers in this category stay English-only, so a translated app stands out in other storefronts.
- **RepCue: HIIT Workout Timer.** The App Store page lists English and Japanese. *Lesson:* a small app can pick a market and do it well.
- **Apple Workout on Apple Watch.** Apple's Spanish (Spain) help page calls the intervals "Ejercicio" and "Recuperación"; the translation review found "Esfuerzo" on Apple's Latin American page. *Lesson:* even Apple uses different words by region. FIT TMR keeps neutral "Trabajo", which Spanish fitness writing uses.
- **Ice Cubes (open-source SwiftUI app).** The repository keeps one `Localizable.xcstrings` and no `.lproj` folders. *Copy:* one catalog for all text. FIT TMR does this for both apps.

**Lessons for FIT TMR**

- Cover the large Asian markets; many competitors do not.
- Use the gym's words first and Apple's terms where they are clear. Record the choice in a glossary.
- Translate the App Store listing and screenshots, not only the app.
- Keep one String Catalog for every target.

### Why we would do it

- Apple reported 2025 App Store billings and sales of $562B in China, $453B in the US, $184B in Europe and $52B in Japan. Most of that is outside English.
- `LocalizedStringResource` is also the type that App Intents needs for display names and phrases (see [App Intents and Siri](app-intents-siri.md)).
- Translated VoiceOver text makes [spoken cues](spoken-cues.md) and [VoiceOver announcements](voiceover-announcements.md) usable outside English.
- Xcode 27 can draft translations with a coding agent from the String Catalog editor, which lowers the cost of a first pass.

### Why we might not

- Every new text needs ten reviewed translations and each language's plural forms.
- Long translations break layouts. Each new screen needs language layout tests.
- Machine or agent translation without native review is a quality risk (the Russian "Работа" case).
- App Store listings and screenshots must be produced in each language.

### How it fits FIT TMR today

- `FitnessTimer/Resources/Localizable.xcstrings` serves the iOS app, the watch app and `swift test`.
- `Scripts/tests/test_string_catalog.py` requires a reviewed translation and the CLDR plural forms in every language of the project's `knownRegions`. `Scripts/tests/test_source_strings.py` fails when a user-facing literal has no catalog key.
- `FitnessTimerTests/LocalizationTests.swift`, `FitnessTimerUITests/SpanishLocalizationTests.swift`, `FitnessTimerWatchUITests/WatchSpanishLocalizationTests.swift`, `FitnessTimerUITests/LanguageLayoutTests.swift`, `FitnessTimerWatchUITests/WatchLanguageLayoutTests.swift` and `FitnessTimerUITests/LongTextLayoutTests.swift` cover text and layout.
- `Marketing/AppStore/listing-<language>.md` holds each listing; `Marketing/AppStore/<language>/` holds the screenshots.

## Technical plan

### What was built

Spanish first, then nine more languages, then a translation review. All merged into `main` on 2026-10-31.

- **Catalog and build settings.** One catalog, `FitnessTimer/Resources/Localizable.xcstrings`. `Package.swift` sets `defaultLocalization: "en"` and processes the catalog, so `swift test` compiles it on macOS. `Configuration/Shared.xcconfig` sets `SWIFT_EMIT_LOC_STRINGS`, `LOCALIZED_STRING_SWIFTUI_SUPPORT` and `LOCALIZATION_PREFERS_STRING_CATALOGS`. The project has development region `en` and lists `de`, `es`, `fr`, `it`, `ja`, `ko`, `pt-BR`, `ru`, `zh-Hans` and `zh-Hant` in `knownRegions`. `STRING_CATALOG_GENERATE_SYMBOLS` is not set: it covers only manually managed keys, and every key here comes from source.
- **Extraction.** Both targets extract into the one catalog without conflicts. A command-line build does not write the catalog back; compare the `.stringsdata` files in DerivedData with the catalog after you add strings.
- **Domain text.** Domain types use `LocalizedStringResource` with `bundle: .catalog` (the app bundle, or `Bundle.module` under SwiftPM). `String(localized:bundle:locale:)` does not choose the language from `locale`; a resource with its `locale` set does, so tests resolve resources in a named language.
- **Mode names.** `WorkoutMode.title` is a resource. EMOM and AMRAP are marked "do not translate"; REST and INTERVALS translate.
- **Times.** `ClockText` in `FitnessTimer/Domain/LocalizedText.swift` uses `Duration.TimeFormatStyle` (`.minuteSecond`, `.hourMinuteSecond` from one hour) with the `latn` numbering system, so digits stay ASCII for Barlow. VoiceOver values use `Duration.UnitsFormatStyle` with `.wide` width; UI tests expect "42 seconds", not "0:42".
- **Plurals.** "%lld rounds", "%lld rounds +" and the preset-name length messages use plural variants. The forms follow CLDR exactly, so Spanish also has the `many` form, which the app's ranges never reach.
- **Grammar.** Variables that hold durations in words stay in the nominative case. Russian, Japanese and Korean sentences are built so that the case or particle does not depend on the variable. German reorders "Every %@ for %@" with positional specifiers.
- **Layout fixes.** On narrow phones the setup screen moves the cue buttons when the mode labels fill the header, and START may scale its label to stay on one line. The watch title uses the short word for "timer" in Spanish, French, Brazilian Portuguese, Russian and Japanese. The preset Start button and the setup START title no longer wrap or truncate.
- **Tests.** UI tests pin English through `XCUIApplication.withCleanStore()`. `SpanishLocalizationTests` and `WatchSpanishLocalizationTests` run in `es_ES`. `LanguageLayoutTests`, `WatchLanguageLayoutTests` and `LongTextLayoutTests` run German, Russian, Japanese and double-length strings on iPhone and Apple Watch; the iPhone `LanguageLayoutTests` also run Spanish.
- **App Store.** `Scripts/store_listings.py` holds the listing copy per language. `Scripts/store_screenshots.sh` runs the store tests once per language (`STORE_LANGUAGE`) and frames them with captions from `Scripts/store_captions.py`. English uses `Marketing/AppStore/<slot>/`; other languages use `Marketing/AppStore/<language>/<slot>/`.
- **Translation review (2026-10-31).** A native Russian speaker found literal translations, such as «Работа» (a job) for the exercise work phase. One reviewer per language then rechecked every app string, listing and caption against same-language fitness apps, coaching sites and Apple's localized terms. The glossaries, changes, sources and open concerns are in `plans/archive/translation-review/context.md`. "Done" became three entries: `Done`, `finish.title` and `round.finished`.

### Adding a string or a language

1. RED: add a test in `FitnessTimerTests/LocalizationTests.swift` that resolves the new resource in a named locale, or let `Scripts/tests/test_source_strings.py` fail on the new literal.
2. GREEN: add the English key and a reviewed translation for every language, with plural forms. Run `Scripts/tests/test_string_catalog.py`.
3. Run the language layout UI tests on iPhone and Apple Watch.
4. For a new language, add it to `knownRegions`, add its listing in `Scripts/store_listings.py`, its captions in `Scripts/store_captions.py`, and render its screenshots with `Scripts/store_screenshots.sh`.
5. A right-to-left language (Arabic, Hebrew) also needs a right-to-left layout review: reverse progress direction, never the digits.

### Language selection

Rule: rank App Store languages by the market they open, with consumer spend first and iOS downloads second, and take the top ten. Then add Russian, because the task asked for it.

| Rank | Language | Code | Storefronts and evidence |
| --- | --- | --- | --- |
| 1 | English | `en` | United States (about 37% of spend, 22.5% of iOS downloads), United Kingdom, Canada, Australia. |
| 2 | Chinese (Simplified) | `zh-Hans` | China, second in spend (about 17%) and iOS downloads (13.8%); also Singapore and Malaysia. |
| 3 | Japanese | `ja` | Japan, third in spend (about 9%) and iOS downloads (4.7%). |
| 4 | Korean | `ko` | South Korea, about 5% of spend. |
| 5 | German | `de` | Germany (about 3.5% of spend, 2.9% of iOS downloads), Austria, Switzerland. |
| 6 | Chinese (Traditional) | `zh-Hant` | Taiwan (about 2.5% of spend) and Hong Kong. |
| 7 | French | `fr` | France (about 2% of spend, 2.8% of iOS downloads), French Canada, Belgium, Switzerland. |
| 8 | Portuguese (Brazil) | `pt-BR` | Brazil, about 1.8% of spend and fourth in iOS downloads (4.5%, +18%). |
| 9 | Spanish | `es` | Mexico, Spain and Latin America. |
| 10 | Italian | `it` | Italy; the next European market by spend after France. |
| + | Russian | `ru` | Russia is seventh in iOS downloads (3.6%) but not in the top ten by spend; added on request. |

Not chosen: Dutch (small storefront, high English reading), Vietnamese and Indonesian (many downloads, low spend), Hindi (the India storefront reads English), Turkish, Polish and Arabic (each about half a percent; Arabic also needs a right-to-left review).

Limits of the evidence: the spend shares mix iOS and Google Play except for China, and the sources disagree by about one percentage point. The order of the US, China and Japan is the same in every source. Listing in mainland China needs an ICP filing number in App Store Connect; the Simplified Chinese localization does not remove that step. Russian App Store payments are limited for developers outside Russia; a free app is not affected.

### Follow-up work

- Native-speaker review of every language other than Russian.
- VoiceOver in each language on a physical iPhone and Apple Watch. Simulator VoiceOver output is not proof.
- Check "INTERVALLES" in the French mode picker at large accessibility text sizes.
- Pseudolanguage runs (accented, bounded, right-to-left) from the Xcode scheme; these work only when Xcode launches the app.

### Not verified

- Native-speaker review for de, es, fr, it, pt-BR, ja, ko, zh-Hans and zh-Hant.
- VoiceOver output in each language on hardware.

## Research

### Platform availability

- String Catalogs: Xcode 15+, any deployment target. `LocalizedStringResource`: iOS 16, watchOS 9. The `#bundle` macro and generated symbols: Xcode 26. Agent translations and "Generate Translations": Xcode 27 with a configured coding agent. Minimum iOS and watchOS 26 cover all run-time APIs.
- `LOCALIZED_STRING_SWIFTUI_SUPPORT` extracts only `Text()` literals unless `SWIFT_EMIT_LOC_STRINGS` is also on.
- Barlow covers Latin, Latin Extended and Vietnamese. `fc-query` on `Barlow-Regular.ttf` lists no `ja`, `ru`, `el` or `ar`.
- The Translation framework (iOS 18+) translates user content on device at run time. It gives unreviewed output and is not for UI strings. Not used.
- `^[\(n) round](inflect: true)` automatic grammar agreement works only for languages that `InflectionRule.canInflect(language:)` supports. The app uses explicit plural variants instead.
- App Shortcut phrases extract into a separate catalog named `AppShortcuts` (Apple DTS). Needed only with [App Intents and Siri](app-intents-siri.md).

### Entitlements, capabilities and Info.plist keys

- None. `CFBundleLocalizations` is not required when the project lists the regions. Use `InfoPlist.xcstrings` only if the display name changes by language.

### App Review and policy notes

- No review rule requires localization. Machine translation without native review is a quality risk, not a rejection cause.
- Mainland China needs an ICP filing number in App Store Connect.

### Open questions

- Which languages does `InflectionRule.canInflect(language:)` support on iOS 26? Not needed while the app uses plural variants.
- Answered: `swift test` compiles `.xcstrings` from `Package.swift` resources. Both targets extract into one catalog without conflicts.

### Sources

- [Localizing and varying text with a string catalog (Apple)](https://developer.apple.com/documentation/xcode/localizing-and-varying-text-with-a-string-catalog)
- [Localizing your app using agents (Apple, Xcode 27)](https://developer.apple.com/documentation/xcode/localizing-your-app-using-agents)
- [Preparing your app's text for translation (Apple)](https://developer.apple.com/documentation/xcode/preparing-your-apps-text-for-translation)
- [Testing localizations when running your app (Apple)](https://developer.apple.com/documentation/xcode/testing-localizations-when-running-your-app)
- [Build settings reference (Apple)](https://developer.apple.com/documentation/xcode/build-settings-reference)
- [LocalizedStringResource (Apple)](https://developer.apple.com/documentation/foundation/localizedstringresource)
- [Duration.TimeFormatStyle (Apple)](https://developer.apple.com/documentation/swift/duration/timeformatstyle)
- [HIG: Right to left (Apple)](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- [HIG: Writing (Apple)](https://developer.apple.com/design/human-interface-guidelines/writing)
- [WWDC23 Discover String Catalogs, notes](https://wwdcnotes.com/documentation/wwdc23-10155-discover-string-catalogs/)
- [WWDC25 Code-along: Explore localization with Xcode, notes](https://wwdcnotes.com/documentation/wwdc25-225-codealong-explore-localization-with-xcode/)
- [WWDC26 Translate your app using agents in Xcode, transcript](https://nonstrict.eu/wwdcindex/wwdc2026/213/)
- [WWDC23 Unlock the power of grammatical agreement, notes](https://wwdcnotes.com/documentation/wwdc23-10153-unlock-the-power-of-grammatical-agreement/)
- [App Shortcuts phrase localization, Apple DTS forum answer](https://developer.apple.com/forums/thread/768900)
- [App Store localizations (App Store Connect Help)](https://developer.apple.com/help/app-store-connect/reference/app-information/app-store-localizations)
- [Localize App Store information (App Store Connect Help)](https://developer.apple.com/help/app-store-connect/manage-app-information/localize-app-store-information)
- [App Store ecosystem reaches $1.4 trillion (Apple Newsroom, June 2026)](https://www.apple.com/newsroom/2026/06/app-store-ecosystem-reaches-1-point-4-trillion-usd-as-developers-thrive-globally/)
- [Apple App Store ecosystem 2025 by region (AppleInsider)](https://appleinsider.com/articles/26/06/04/app-store-ecosystem-surges-to-14-trillion-globally-in-2025-from-a-certain-point-of-view)
- [App downloads by country 2025 (AppTweak)](https://www.apptweak.com/en/reports/app-downloads-by-country)
- [The 12 highest-revenue app store markets (LocalizeListings)](https://localizelistings.com/blog/12-highest-revenue-app-store-markets)
- [Language plural rules (Unicode CLDR)](https://www.unicode.org/cldr/charts/latest/supplemental/language_plural_rules.html)
- [fastlane deliver: per-locale metadata and screenshots](https://docs.fastlane.tools/actions/deliver/)
- [Pseudolanguages in Xcode schemes (Sarunw)](https://sarunw.com/posts/how-to-test-ui-layout-for-different-languages-with-pseudolanguages/)
- [Barlow subsets: latin, latin-ext, vietnamese (Fontsource)](https://fontsource.org/fonts/barlow/about)
- [Apple Translation framework on device (Blake Crosley)](https://blakecrosley.com/blog/apple-translation-framework-on-device)
- [Seconds Pro Interval Timer (App Store)](https://apps.apple.com/us/app/seconds-pro-interval-timer/id363978811)
- [SmartWOD Timer (App Store)](https://apps.apple.com/us/app/smartwod-timer-wod-clock/id1248966041)
- [Interval Timer - Tabata Timer (App Store)](https://apps.apple.com/us/app/interval-timer-hiit-workouts/id406473568)
- [PushPress Workout Timer (App Store)](https://apps.apple.com/us/app/id826016623)
- [RepCue: HIIT Workout Timer (App Store)](https://apps.apple.com/app/id6776945057)
- [Crear un entreno personalizado en el Apple Watch (Apple Support, es-ES)](https://support.apple.com/es-es/guide/watch/apd66fcd5c5c/watchos)
- [Ice Cubes localization folder (GitHub)](https://github.com/Dimillian/IceCubesApp/tree/main/IceCubesApp/Resources/Localization)
