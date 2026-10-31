# Context

## Studied

Read `docs/research/features/localization.md` completely. It records three comparable implementations from public
sources: Seconds Pro (ten App Store languages), Ice Cubes (one `Localizable.xcstrings`, no `.lproj` folders) and
"Interval Timer - Tabata Timer" (English only). Primary sources used: Apple "Localizing and varying text with a
string catalog", `LocalizedStringResource`, `Duration.TimeFormatStyle`, "Testing localizations when running your
app" (links in the research doc).

Experiments (scratch package, not committed):
- SwiftPM compiles `.xcstrings` resources. `LocalizedStringResource` with `bundle: .atURL(Bundle.module.bundleURL)`
  and `locale = es` resolves the Spanish value and the `es` plural forms.
- `String(localized:bundle:locale:)` ignores `locale` for the language choice; it only formats.
- Interpolated resources and `Duration` values with `format:` resolve in the outer resource's locale.
- `Duration.TimeFormatStyle` gives "0:05", "1:15", "1:00:00" in `en` and `es`; `ar_EG` needs the `latn`
  numbering system for ASCII digits; `fi_FI` uses "." as the separator.

## Decisions

- Spanish "preset" is "preajuste" (Apple's Spanish term). "Haptics" is "Vibración".
- Countdown prompts are short: "Siguiente ronda en", "Descanso en", "Trabajo en", "Terminas en".
- AMRAP "elapsed" is "Llevas 2:30"; completion "10:00 complete" is "Tiempo total: 10:00".
- Phase values for VoiceOver are plain resolved strings, because a `Text` value inherits `.textCase(.uppercase)`.
- The watch round line stays "Ronda 4 / 10" (compact form).

## Evidence

- RED: `LocalizationTests` did not compile (resources and `spokenTime` missing). GREEN: `swift test` 84 tests;
  iOS unit tests 88 tests passed.
- Upstream `integrate/platform-batch` fails `LayoutTests.testAllModesFitEveryRotationWithoutScrolling` on the
  iPhone 17e simulator (390 × 844): the START row ends at y = 853.7. The setup spacers now have a 12 pt minimum
  instead of 24 pt.
