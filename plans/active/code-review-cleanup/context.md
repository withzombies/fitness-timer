# Context: code review cleanup

## Source

- Date: 2026-11-02, from commit 6c7cd63 on main.
- A full review, file by file, with the workflow `full-code-review` (run `wf_4039c471-3ea`).
- 18 file-group reviewers and 3 cross-cutting reviewers: DI and composition, duplication and awkward APIs, dead code with grep evidence.
- One adversarial verifier for each reviewer. 210 findings went in: 200 were confirmed or corrected, and 10 were refuted.
- One lead reviewer merged the findings into plan.md and spot-checked the 10 with the most effect.
- 355 files were read: Swift sources and tests, Python scripts and tests, xcconfigs, plists, schemes, test plans, the project file, docs and plans.
- Manual spot check: item 10 (`WorkoutKeepAlive.swift:86-88` asks for Health access a second time) and item 47 (the watch path setter does not reset a completed session). Both are real in the code.

## Limits

- The review only read files. It did not run `Scripts/verify.sh` or xcodebuild.
- The research step of AGENTS.md (three comparable implementations) was not done in the review. Do it for each item that adds behavior (items 44-47, 54, 57), and record the sources here.
- Items 62 and 65 and the untracked `plans/active/background-live-activity-review/` folder need an owner decision.

## Studied implementations

(Add the sources here as you do the items.)

## Item 17 evidence

- Saved `xcodebuild -showBuildSettings` (both schemes, the widget target and all targets, Debug and Release) and the built Release Info.plists (app, embedded appex, embedded watch app) before and after.
- Settings diff: only the deleted keys left. Keys that fell back to Xcode defaults: `ALWAYS_SEARCH_USER_PATHS` (YES), `GCC_TREAT_WARNINGS_AS_ERRORS` and `GCC_WARN_64_TO_32_BIT_CONVERSION` (NO), and `CODE_SIGN_IDENTITY` ("Apple Development", the current name for "iPhone Developer"). The repo has no C, ObjC, C++ or Metal sources, so none of these change a build. `BUNDLE_LOADER` on UI tests was empty, and `SKIP_INSTALL` on test bundles defaults to YES, so both resolved values are unchanged. The widget gains `INFOPLIST_KEY_CFBundleDisplayName`.
- Built Info.plists: identical before and after for all three bundles.
- The Release build, and build-for-testing for both schemes, finish with 0 warnings.
- Not done here: the signed archive before the next release (the plan's archive check for signing).

## Item 18 evidence

- Shared schemes are now `FitnessTimer` and `FitnessTimerWatch`. `xcodebuild -list` also shows `FitnessTimerWidgets`, which Xcode makes automatically and which is not committed.
- `xcodebuild -showTestPlans`: `FitnessTimer` has `FitnessTimer` (default) and `FitnessTimerStore`. `FitnessTimerWatch` has `FitnessTimerWatch` (default) and `FitnessTimerWatchStore`. The default plans did not change, so Cloud Test actions that use the default plan do not change. A Cloud run was not done for this item.
- `PYT` passes. `build-for-testing -scheme FitnessTimer -testPlan FitnessTimerStore` on the iOS 27.2 verification simulator has 0 warnings.
- Store captures went to `STORE_OUTPUT_DIR=/tmp/store18/out`, so the committed PNGs did not change. On iPhone 17 Pro Max (iOS 26.5), 4 `StoreScreenshotTests` failed with "not hittable". This is the known iOS 26.5 problem, not the scheme change. The iPhone run passed on the iOS 27.2 verification simulator (`STORE_IPHONE_ID`). The watch run passed with `STORE_DEVICES=watch STORE_SLOTS=watch-46mm`.

## Item 19 evidence

- `.gitignore` lost `DerivedData/`, `*.xcresult/`, `*.py[cod]`, `*.xcuserstate` and `*.xcscmblueprint`. Scripts write derived data and result bundles under `.build/`, Python 3 writes bytecode in `__pycache__/`, and `*.xcuserstate` lives in `xcuserdata/`. `git status --ignored --porcelain` lists the same ignored paths before and after.
- `.swiftformat`: `--indent 4` and `--self remove` are the defaults; `--exclude .build` only. `swiftformat --lint .`: 0/109 files need formatting, the same 109 Swift files as before.
- `.swiftlint.yml`: `FitnessTimerWidgets` is now linted (108 files, was 106); `reporter: xcode` is the default. `swiftlint lint --strict`: 0 violations.

## Item 20 evidence

- `distribute.py`: the archive-stage bundle checks are gone; `inspect_app` still checks bundle metadata, signing and entitlements on the exported IPA. The manifest keeps `verification_log_sha256` in place of the `verification` dict and `bundle_verified`. Manifests written before this change no longer load (no backward compatibility needed).
- `store_assets.py`: `check` is gone (`test_store_outputs.py` still calls `check_all`); `compose` no longer writes the listing files; `listing` is the only writer. `store_listings.py` lost the unused `"name"` field.
- `PYT`: 98 tests pass. `store_assets.py listing --out <empty dir>` output equals the committed listing files. `swiftformat --lint .` and `swiftlint lint --strict` are clean.
- Not done here: a real `distribute.py build` and upload; they need signing keys and a release.
