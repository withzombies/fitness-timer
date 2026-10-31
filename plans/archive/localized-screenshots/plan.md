# Per-language App Store screenshots

Capture the App Store screenshots in all 11 app languages and frame them with translated captions, so each App
Store localization shows the app in its own language.

- The store UI tests take the language from `STORE_LANGUAGE` (`TEST_RUNNER_STORE_LANGUAGE` in xcodebuild) and
  check localized phase names and spoken times.
- `Scripts/store_screenshots.sh` builds once per device and tests once per language.
- `Scripts/store_assets.py` composes one set per language; captions live in `Scripts/store_captions.py`.
- English keeps `Marketing/AppStore/<slot>/`, so the English files and their links do not move; other languages
  write `Marketing/AppStore/<language>/<slot>/`.

Acceptance: 121 screenshots (11 per language) pass `Scripts/tests/test_store_outputs.py`; every frame reviewed by
eye for overflow; lint and Python tests green.
