# Context

Study (2026-10-31):
- fastlane snapshot (https://docs.fastlane.tools/actions/snapshot/): runs the UI tests once per device and
  language, passes the language to the test runner (a temporary file plus `FASTLANE_LANGUAGE`), and sorts output
  by language and device. Taken: one test run per language, one output folder per language.
- fastlane frameit (https://docs.fastlane.tools/actions/frameit/): localized titles come from per-language
  `title.strings`/`keyword.strings`, with a font configured per frame; CJK needs its own font. Taken: captions per
  language in data, and a CJK-aware font choice (here through the page `lang` attribute).
- App Store Connect, "Upload app previews and screenshots"
  (https://developer.apple.com/help/app-store-connect/manage-app-information/upload-app-previews-and-screenshots):
  other localizations get assets through the language menu of the version page or Media Manager.

Decisions:
- `TEST_RUNNER_` environment variables reach the runner without rebuilding, so one build serves all languages.
- English stays in the slot folders: another agent's uncommitted English PNGs live in the main checkout.
- Barlow has Latin glyphs only. Russian, Japanese, Korean and Chinese use system fonts. CJK headlines are 130px
  (phone) with line height 1.06; the iPad headline is 90px (Russian) or 80px (CJK) because about 196px stay above
  the iPad frame. A script shrinks any headline line wider than the page.
- Captions use the app's terms (Work/Rest phase names, mode names) and each listing's register (formal Russian
  "вы", Korean "-습니다"; French "vous").

Evidence (2026-10-31): `Scripts/store_screenshots.sh` on temporary iPhone 17 Pro Max, iPad Pro 13-inch (M5) and
Apple Watch Series 12 (46mm) simulators (iOS/watchOS 27.2) passed every store test in all 11 languages and wrote
121 screenshots; `test_store_outputs.py` passes. Every frame was reviewed in contact sheets. English was not
recommitted: a fresh English render differs from the committed set only in the status-bar and watch clocks.
Seen, not changed: in French and Russian the app shrinks "INTERVALLES"/"ИНТЕРВАЛЫ" in the setup mode picker
because the cue buttons share the header row; that is the app's current layout, captured as it is.
