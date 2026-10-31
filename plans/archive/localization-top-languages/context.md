# Context

## Inputs read

AGENTS.md, README.md, `docs/research/features/localization.md`, the String Catalog, the catalog and source-string
tests, `LocalizedText.swift`, `LocalizationTests.swift`, the Spanish UI tests on iPhone and watch,
`LongTextLayoutTests.swift`, `Scripts/store_assets.py` and `Marketing/AppStore/README.md`. The archived Spanish
plan is in `plans/archive/localization-es/`.

## Studied implementations and sources

- App Store Connect localizations list (Apple): 50 App Store languages and their codes.
- Apple newsroom, June 2026: App Store ecosystem billings and sales in 2025 by region.
- AppTweak, app downloads by country 2025: iOS downloads per storefront.
- LocalizeListings, 12 highest-revenue app store markets: 2025 consumer spend shares from data.ai/Sensor Tower,
  Statista and AppMagic.
- Comparable apps: Seconds Pro (ten languages, including Japanese, Portuguese and Simplified Chinese); Ice Cubes
  (one String Catalog); Interval Timer - Tabata Timer (English only).
- Unicode CLDR language plural rules chart: cardinal categories per language.

## Decisions

- Simulators: iPhone 18 Pro `1B934AE6-1152-425D-B187-901246733C3F`, Apple Watch SE 3 (44mm)
  `EBF710EB-5733-41E6-865D-6A041533E985`. Full `Scripts/verify.sh` runs only in Xcode Cloud.
- Plural variants follow CLDR exactly, so Spanish also gets the `many` form (used for millions, never reached by the
  app's ranges, but required by the rules).
- Variables that hold durations in words stay in the nominative case. Russian, Japanese and Korean sentences are
  built so that the case or particle does not depend on the variable.
