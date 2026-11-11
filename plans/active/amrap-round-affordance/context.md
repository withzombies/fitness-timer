# Context

The supplied IMG_0025.png is the failing visual baseline: a 14 pt text plus inside an orange capsule makes the full-card action resemble a nested button. RunningWorkoutView.addRoundButton(large:) owns both presentations. TimerPreviews.swift includes a Duo wide AMRAP preview. Existing LaunchTests.testAmrapRoundControls exercises increment/decrement; LayoutTests and PoseLayoutTests exercise layouts.

Research: searched Apple primary sources and read the relevant content in Buttons (https://developer.apple.com/design/human-interface-guidelines/buttons), Labels (https://developer.apple.com/design/human-interface-guidelines/labels), and SwiftUI Button (https://developer.apple.com/documentation/swiftui/button). Compared image-only controls, text/icon labels, and custom button label views. Chosen: decorative symbol in the existing custom label, preserving one action and spoken label. Rejected enlarging the orange capsule because it retains the nested-button appearance. No proprietary implementations studied.

Unrelated pre-existing change: FitnessTimer/Resources/InfoPlist.xcstrings; do not stage it.

Visual RED: supplied screenshot demonstrates the tiny glyph and misleading capsule. This presentation-only change uses visual comparison and existing behavior tests rather than an artificial implementation-mirroring unit test.

Verification so far: swiftformat and strict SwiftLint passed; 122 Python tests and 206 portable Swift tests passed. Native Debug/Release builds completed; full iOS/watchOS tests running under .build/Results/Verification-20261111T163847Z-cOQCry.

Duo visual GREEN: opened iPhone Duo iOS 27.2 in Device Hub with Open pose, installed the new Debug app, and inspected the wide AMRAP screen. The orange plus is unframed and clearly visible beneath the count. Separate taps on the count, plus, and empty lower-right card area changed the accessible count 0 → 1 → 2 → 3. Accessibility tree exposes one Add round button with the count value and no separate plus element. VoiceOver spoken output was not audited.

iOS 26.5 full suite: 274 tests passed (344 expanded runs), two HelpLinksTests failed because help.tv is absent; isolated retry reproduced both failures. AppInformationView.swift gates the TV section behind iOS 27 availability, while these tests unconditionally expect it. That source/test mismatch is outside this decorative change; neither file was changed. Full iOS 27.2 rerun: .build/Results/AmrapIOS27.xcresult (in progress).

Full watch verification passed: 213 tests (275 expanded runs), zero failures/runtime warnings. Native Debug/Release builds produced no compiler warnings. iOS 27.2: 275 tests passed (345 expanded runs), one Spanish phase test timed out in Prepárate instead of Trabajo; isolated retry in progress. This run also reported an audio-session runtime warning in AudioCuePlayerTests.swift. Help tests passed on 27.2. No commit while full verification remains red.

Isolated iOS 27.2 Spanish phase retry passed (15.710 seconds), result .build/Results/AmrapPhaseRetry.xcresult. Final diff check passed. Full default verification remains red due to the reproducible iOS 26.5 help expectations; changes left uncommitted.

User explicitly requested commit and push after being informed of the verification failures. Commit only the round-card source and task notes; preserve the unrelated InfoPlist.xcstrings edit. Verification limitations above remain unresolved.
