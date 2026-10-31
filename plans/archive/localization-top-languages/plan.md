# Top App Store languages

Status: complete on 2026-10-31. Merged into `main`. Follow-ups are in `tasks.md` under Later.

## Goal

Add the top ten App Store languages by market, plus Russian, to the iOS and watch apps. English and Spanish
already exist. The chosen list and the evidence are in `docs/research/features/localization.md`.

New languages: German (`de`), French (`fr`), Italian (`it`), Japanese (`ja`), Korean (`ko`), Portuguese (Brazil)
(`pt-BR`), Russian (`ru`), Chinese Simplified (`zh-Hans`) and Chinese Traditional (`zh-Hant`).

## Approach

1. `Scripts/tests/test_string_catalog.py` reads the supported languages from `knownRegions` in the native project,
   requires a translated value for every entry in each language, and compares plural variants with the CLDR
   cardinal categories of the language.
2. One commit per language: add the region to `knownRegions` (RED), then translate every entry (GREEN).
3. Unit tests resolve domain text, plurals and Foundation durations in each language.
4. UI tests run German, Russian and Japanese on iPhone and one run per script family on Apple Watch. Review the
   screenshots for wrapped titles, clipping and fallback-font problems, and fix the views.
5. App Store listing copy per language in `Scripts/store_assets.py`, with limit tests, written to
   `Marketing/AppStore/listing-<lang>.md`.
6. README, AGENTS.md and the research doc.

## Acceptance

- Python script tests, `swift test -Xswiftc -warnings-as-errors`, `swiftformat --lint .` and
  `swiftlint lint --strict` pass.
- Both schemes build for testing with zero warnings.
- The new UI tests pass on iPhone 18 Pro and Apple Watch SE 3 (44mm). `Scripts/verify.sh` runs in Xcode Cloud.
