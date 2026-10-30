# Evidence

## Reproduction and fix
Actual iPhone Duo simulator B60367A3-675F-4F86-95A5-82FBC2E4349B, iOS 27.2 matching Xcode 27.2. Inner display is screen 3; outer is screen 1. Initial inner landscape capture `/tmp/duo-before.png` shows Rest digits exceeding the viewport and hiding controls. RED UI regression (`/tmp/duo-red2.log`): preparation Pause extended to y=681.7 beyond a 951×669 viewport.

Removed WorkoutView's forced 480-point minimum content height and TimerDisplay's width-only sizing. Short regions use compact gaps/controls; setup fields use a row where space permits. Running layouts reserve height for headers, controls, round controls and feedback before sizing the clock. RoundSchedule is extracted into its own bounded panel; long schedules scroll internally. Preparation/completion use available height. Accessibility and tiny windows retain outer scrolling, with bounce only for overflow. Replaced code was deleted. Native ArrangementView remains outside scrolling containers.

## Research before coding
Read Apple's public walkthrough and source snippets: https://developer.apple.com/videos/play/tech-talks/111463/ ; full HIG https://developer.apple.com/design/human-interface-guidelines/designing-for-iphone-duo.md ; full ViewThatFits guide https://developer.apple.com/documentation/swiftui/viewthatfits.md . Studied arrangement adaptation from actual reserved regions, preserving session/controls through poses, and available-space alternatives with scrolling fallback. No proprietary implementation was reviewed.

## Regression coverage
New `FitnessTimerUITests/LayoutTests.swift` covers four modes × four device rotation requests, setup/preparation/running controls, swipe displacement, paused time/round preservation, resuming, and completion. Expanded preparation rotation coverage in LaunchTests. Completion uses real EMOM controls (15 seconds, one round), verifies configuration, and checks completion case-insensitively because SwiftUI exposes `COMPLETE`. No production clock acceleration or test-only UI was added. Rotation waits for stable actual viewport geometry, including floating-point residue, rather than fixed point coordinates or an assumed aspect ratio.

Earlier fixtures and geometry assumptions failed and were corrected, never skipped. Uninstalling only the simulator UI test runner forced a current rebuilt fixture to execute. Separate result bundles avoid concurrent default xcresult path collisions.

## Native Device Hub validation
Device Hub became accessible on the follow-up run. Its actual Closed, Partially Open, Open and Rotate Right controls were used, rather than relying on XCTest orientation requests. The native matrix in `.build/Results/DuoNativePoses.xcresult` passed all 12 pose/rotation configurations, exercising all four modes in each (48 combinations), in 758 seconds with zero failures. The operator selected the native pose after app launch and tapped the existing Intervals mode to release each test gate. Device Hub visual captures confirmed full inner portrait, both landscape directions, both hinge split directions and the outer display. A suspected clipped setup adjustment during a transition did not reproduce in settled poses; all setup buttons passed bounds, hit-target and value-restoration checks. No further production layout edits were made.

`PoseLayoutTests.swift` adds all-field adjustment checks and setup/preparation/running/paused/resume reachability and no-scroll assertions. It locates the primary ScrollView by its control identifier, so a secondary fold summary cannot accidentally supply the viewport. Default automated execution checks one current pose. For coordinated native testing, set `TEST_RUNNER_POSE_VALIDATION=manual` and `TEST_RUNNER_POSE_COUNT=12` on xcodebuild and select each pose after the `Waiting for Device Hub pose N` message, then tap Intervals. Configurations 1–4 were closed, 5–8 partially open, and 9–12 fully open; each group covered four successive physical rotations. No app-side test hooks were added. The final test records viewport/control frames and paused time as text attachments: XCTest raster capture returns black inner-display images in this runtime, so those images must not be treated as visual proof.

The original XCTest-only limitation remains relevant to reproducibility: requesting Portrait did not rotate the Duo interface. Actual native rotation controls are required. Supported outer-display iPhone orientation policy still follows the system; an upside-down physical pose does not imply an independently supported upside-down outer interface.

After the complete matrix, Device Hub again returned `cgWindowNotFound`, including after reopening it. The final active-session fold transition, completed-screen cross-fold check, and a distinct tent-angle check are pending restored access. The user was asked asynchronously to unlock the Mac and leave the Duo window open. Standard completion and per-pose pause/resume behavior already passed; do not claim these establish cross-fold session preservation.

Additional primary tool reference: https://developer.apple.com/documentation/xcode/interacting-with-your-app-in-device-hub.md describes native rotation controls, orientation menus, and Option-drag for arbitrary hinge angles.

## Final verification evidence
- Final iPhone 17 Pro iOS 26.5 layout suite: 3 UI tests, 0 failures, exit 0 (`.build/Results/PhoneLayoutVerified.xcresult`; `/tmp/phone-layout-verified.log`).
- Final iPad mini iOS 26.5 layout suite: 3 UI tests, 0 failures, exit 0 (`.build/Results/iPadLayoutVerified.xcresult`; `/tmp/ipad-layout-verified.log`).
- Final Duo iOS 27.2: all 9 iOS UI tests passed, including 16 mode/rotation requests, completion and paused-session preservation. Full gate log `/tmp/duo-verify-final.log`.

- `Scripts/verify.sh` completed with exit 0: strict format/lint, 6 Python tests, 38 portable Swift tests, 40 native unit tests on each platform, Debug/Release builds for both schemes, 9 iOS UI and 8 watch UI tests. Watch Series 12 (42mm), watchOS 27.2. Watch interval adjustment retention and pinned-action overlap regressions passed. No skipped or disabled tests.

Follow-up full gate: `/tmp/native-pose-full-verify.log`, `Scripts/verify.sh` exit 0 on iPhone 17 Pro iOS 26.5 and Watch Series 12 (42mm) watchOS 27.2: Debug/Release, strict format/lint, 6 Python tests, 38 portable Swift tests, 40 native unit tests per platform, 10 iOS UI tests, 8 watch UI tests. After replacing unusable raster attachments with layout records, the final PoseLayoutTests source rebuilt and passed on Duo (`.build/Results/PoseLayoutFinal.xcresult`, `/tmp/pose-layout-final.log`, exit 0). The 48 native matrix checks use the same assertions and behavior; only the attachment representation changed afterward.
