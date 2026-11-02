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
