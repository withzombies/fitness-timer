# Evidence

## Reproduction and fix
Actual iPhone Duo simulator B60367A3-675F-4F86-95A5-82FBC2E4349B, iOS 27.2 matching Xcode 27.2. Inner display is screen 3; outer is screen 1. Initial inner landscape capture `/tmp/duo-before.png` shows Rest digits exceeding the viewport and hiding controls. RED UI regression (`/tmp/duo-red2.log`): preparation Pause extended to y=681.7 beyond a 951×669 viewport.

Removed WorkoutView's forced 480-point minimum content height and TimerDisplay's width-only sizing. Short regions use compact gaps/controls; setup fields use a row where space permits. Running layouts reserve height for headers, controls, round controls and feedback before sizing the clock. RoundSchedule is extracted into its own bounded panel; long schedules scroll internally. Preparation/completion use available height. Accessibility and tiny windows retain outer scrolling, with bounce only for overflow. Replaced code was deleted. Native ArrangementView remains outside scrolling containers.

## Research before coding
Read Apple's public walkthrough and source snippets: https://developer.apple.com/videos/play/tech-talks/111463/ ; full HIG https://developer.apple.com/design/human-interface-guidelines/designing-for-iphone-duo.md ; full ViewThatFits guide https://developer.apple.com/documentation/swiftui/viewthatfits.md . Studied arrangement adaptation from actual reserved regions, preserving session/controls through poses, and available-space alternatives with scrolling fallback. No proprietary implementation was reviewed.

## Regression coverage
New `FitnessTimerUITests/LayoutTests.swift` covers four modes × four device rotation requests, setup/preparation/running controls, swipe displacement, paused time/round preservation, resuming, and completion. Expanded preparation rotation coverage in LaunchTests. Completion uses real EMOM controls (15 seconds, one round), verifies configuration, and checks completion case-insensitively because SwiftUI exposes `COMPLETE`. No production clock acceleration or test-only UI was added. Rotation waits for stable actual viewport geometry, including floating-point residue, rather than fixed point coordinates or an assumed aspect ratio.

Earlier fixtures and geometry assumptions failed and were corrected, never skipped. Uninstalling only the simulator UI test runner forced a current rebuilt fixture to execute. Separate result bundles avoid concurrent default xcresult path collisions.

## Material device limitations
User explicitly requests every rotation. iPhone/iPad rotation runs emit interface-orientation changes. On Duo, XCTest changes the requested device orientation to Portrait, but no interface event follows: primary content stays 951×669. All four requests exercise fit/state assertions, but they do not establish four independently rendered Duo orientations. Actual Duo inner portrait and folded/tent/outer-display transitions remain unverified. Device Hub and Xcode computer-use calls return `cgWindowNotFound`, including after opening the project; inventory exposes no accessible windows. Documented simctl IO has display power/geometry, no fold-pose control. Outer screenshot is black in the current inner-display pose. Do not infer pose validation from generic resizing or device rotation requests.

Supported iPhone orientation policy remains portrait and both landscapes; upside-down requests check stability without claiming an independently supported upside-down iPhone layout.

## Final verification evidence
- Final iPhone 17 Pro iOS 26.5 layout suite: 3 UI tests, 0 failures, exit 0 (`.build/Results/PhoneLayoutVerified.xcresult`; `/tmp/phone-layout-verified.log`).
- Final iPad mini iOS 26.5 layout suite: 3 UI tests, 0 failures, exit 0 (`.build/Results/iPadLayoutVerified.xcresult`; `/tmp/ipad-layout-verified.log`).
- Final Duo iOS 27.2: all 9 iOS UI tests passed, including 16 mode/rotation requests, completion and paused-session preservation. Full gate log `/tmp/duo-verify-final.log`.

- `Scripts/verify.sh` completed with exit 0: strict format/lint, 6 Python tests, 38 portable Swift tests, 40 native unit tests on each platform, Debug/Release builds for both schemes, 9 iOS UI and 8 watch UI tests. Watch Series 12 (42mm), watchOS 27.2. Watch interval adjustment retention and pinned-action overlap regressions passed. No skipped or disabled tests.
