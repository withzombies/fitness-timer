# Tasks

## Now

## Next

## Later
- Spanish App Store screenshots (`Scripts/store_screenshots.sh` with a locale argument).
- Native-speaker review of the Spanish strings listed in the final report.
- VoiceOver check in Spanish on a physical iPhone and Apple Watch (simulator output is not proof).
- More languages (German, French, Portuguese, Japanese) after the string set is stable.

## Blocked

## Done
- Coordinator, at merge: audited strings from every other branch and main (none missing); added `Scripts/tests/test_source_strings.py`; replaced the spacer workaround with cue buttons beside START on narrow phones; full `Scripts/verify.sh` exit 0 on iPhone 17e and Apple Watch SE 3 44mm.
- String Catalog shared by iOS, watchOS and `swift test`; Spanish translations with plural variants.
- Domain text as `LocalizedStringResource`; Foundation duration formatting; spoken VoiceOver times.
- Unit tests for Spanish text, plurals and durations; UI tests pinned to English and found by identifier.
- Spanish UI tests on iPhone and watch, including layout checks and accented text screenshots.
- Spanish App Store listing copy with limit tests.
- README, AGENTS.md and research doc updated.
