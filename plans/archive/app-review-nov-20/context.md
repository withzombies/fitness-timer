# Context

## Study (2026-11-20)

Searched Apple documentation and read the public guides/API reference and relevant embedded implementation examples before changing artwork:

1. https://developer.apple.com/design/human-interface-guidelines/app-icons/ — system masks square artwork into a watchOS circle; full-bleed opaque background and centered content; lighten black backgrounds. Reviewed Photos/Settings platform examples and Home/Podcasts simplicity examples. Retain the existing asset-catalog PNG pipeline; a layered icon migration is out of scope.
2. https://developer.apple.com/documentation/widgetkit/activityconfiguration — ActivityConfiguration describes Live Activity content and conforms to WidgetConfiguration; a Widget type does not establish a gallery widget.
3. https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities — reviewed Emoji Rangers attributes, ActivityConfiguration/Lock Screen, compact/minimal/expanded, request/update/end examples and the complete relevant guide. Live Activities can be offered without gallery widgets; foreground start and user authorization are required; iPad and iPhone support Lock Screen presentations.

No unavailable proprietary source was reviewed.

## Repository evidence

- `Design/Icons/FitTmrMark-watch.svg` has a #0B0B0C background and circular-safe centered lettering.
- `Scripts/store_assets.py` maps this SVG to the Watch AppIcon-1024.png and renders via Chrome, stripping alpha through ImageMagick.
- `FitnessTimerWidgets/FitnessTimerWidgets.swift` registers only WorkoutLiveActivity; its ActivityConfiguration has Lock Screen, Dynamic Island and small-family presentations.
- `FitnessTimer/Services/LiveActivityController.swift` requests the activity when permitted; `WorkoutSetupView` starts via START.
- Existing untracked `Marketing/AppStore/app-review-response.md` contains the previous review reply; preserve it and create `app-review-response-nov-20.md`.
- Exact review iPad Air 11-inch M3 is unavailable. Available iPads include M4 Air and M5 Pro; use available iPad simulator and disclose that limitation.

## Verification

- RED: `python3 -m unittest discover -s Scripts/tests -p test_store_assets.py -k test_watch_icon_background` failed as intended: background channel 11 is not greater than 128.

- GREEN: regenerated through `python3 Scripts/store_assets.py icons`; all 26 tests in test_store_assets.py passed. iPhone PNG remained byte-identical.
- Inspected corrected 1024px PNG: chalk background, dark FIT/TMR, orange progress accent; geometry unchanged.
- `Scripts/verify.sh` source gates passed: SwiftFormat, strict SwiftLint, Python discovery and all 206 portable Swift tests. Release and Debug test builds succeeded for both schemes; native tests still running.
- iPad Air 11-inch (M4), iPadOS 27.2: installed fresh Release simulator app, launched with in-memory settings, muted audio, real-time clock and skipped Health launch sheet. Started default EMOM. System requested Allow, then Always Allow on a later session. After authorization, swiping down from the screen top center displayed the actual EMOM Live Activity with Work 0:47, round 3/10 and total 7:47. Device Hub screenshot inspected. Exact M3 review iPad and physical-device testing are unavailable; no claim otherwise.
- Simulator builds disable signing, so HealthKit logs missing entitlement and falls back to audio-only as expected. This does not verify Health-enabled background phase updates. Production code was not changed.
- Native test automation brings Device Hub to its own test devices; complete manual Watch/iPhone checks after tests to avoid interfering with that automation.

- Watch manual check: fresh Release app installed on Apple Watch Series 12 (42mm), watchOS 27.2. Opened grid using Digital Crown in Device Hub; FIT TMR icon visibly circular, light against black, both dark text rows readable at physical-size zoom.
- iPhone manual check: fresh Release app on iPhone 18 Pro, iOS 27.2. Default EMOM started; Home Screen showed compact orange phase clock in Dynamic Island. Touch-and-hold displayed expanded EMOM / Work / round / remaining-total presentation. These observations support the review reply; no phone/watch synchronization is implied.

## Final verification

- `SIMULATOR_ID=2CA18573-9D71-42A3-AD12-277AA33103D9 WATCH_SIMULATOR_ID=07868512-1648-4CC5-B2E1-C8EC242BA565 Scripts/verify.sh` exited 0.
- SwiftFormat and strict SwiftLint passed; 123 Python tests passed; 206 portable Swift tests passed.
- Both native schemes: Release BUILD SUCCEEDED, Debug TEST BUILD SUCCEEDED, TEST EXECUTE SUCCEEDED. No compiler or linter diagnostics.
- xcresult summaries: iOS 276 tests (346 parameter-expanded runs), watchOS 213 tests (275 expanded runs), zero failures, zero skipped tests in the verification plans.
- Both xcresult summaries include the audio-session MainActor runtime warning in unchanged `FitnessTimerTests/AudioCuePlayerTests.swift`. This warning was already recorded for iOS in `plans/active/amrap-round-affordance/context.md` and the existing external TestFlight task. It is not a compiler/linter warning and was not suppressed or changed here.
- Evidence: `.build/app-review-nov-20-verify.log` and `.build/Results/Verification-20261120T142630Z-WMd4Ze/{FitnessTimer,FitnessTimerWatch}.xcresult` (ignored local artifacts).
- `git diff --check` passed. No app/extension behavior, target settings, signing or versions changed. Existing unrelated untracked files remain untouched.
- Dated reply is ready for the replacement build; no build upload, App Store Connect message or submission was performed.
