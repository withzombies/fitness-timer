# Context and implementation evidence

## Environment

The initial workspace was empty and not a Git repository. Git is initialized on `main`. The user upgraded Xcode during implementation from 26.6 to 27.2 RC (27B48), Swift 6.4.2. XcodeGen 2.46.0, SwiftLint 0.64.1, SwiftFormat 0.64.0, and iOS 26.5/27.2 simulator runtimes are installed. The user completed Xcode's license/first-launch requirements locally.

Xcode 26.6's simulator test-service handshake failed on this macOS 27.2 host. Updating Xcode resolved test execution. This is no longer a blocker. The portable SwiftPM harness compiles the same domain/timing sources and sounds without adding an app runtime dependency.

## Product decisions and design

The user selected a working MVP, iOS 26+, EMOM/AMRAP/Rest/work-rest modes, foreground-only audio with sleep prevention, beeps plus distinct start/completion tones, and no final rest after the last work interval. The initial countdown adds three seconds. Later countdowns use the outgoing interval's final three seconds so EMOM stays on schedule. Pause/resume adds no preparation. One in-memory session survives layout changes; background time is reconciled silently on return.

Follow the user-supplied `Fitness Timer.html` and `Fitness Timer-png.zip`, preserved unchanged. Studied phone setup, preparation, running/paused/complete states, iPad EMOM, and Duo AMRAP layouts. Watch reference images do not add a watchOS target. Bundled Barlow/Barlow Condensed fonts and OFL notices came directly from google/fonts. Extracted design files and validation captures stay in ignored `.build/`.

The latest user clarification makes every upcoming interval visibly count down 3, 2, 1 alongside the beeps. `TimerReadout` selects the next-phase or completion prompt; `TimerDisplay` renders it. Paused intervals retain ordinary time formatting. The 18 SwiftUI previews cover modes, states, countdowns, small/wide windows, portrait/landscape, and accessibility text. Preview audio and screen-awake adapters have no platform side effects. Debug builds compile the preview macros; canvas rendering was not verified because native computer-use startup was unavailable.

## Implementation and review

- `project.yml` defines app, Swift Testing and XCTest UI targets with Swift 6 language mode, complete concurrency and compiler warnings as errors. XcodeGen output is ignored. Debug/Release settings share the same gates.
- Pure Sendable configuration, snapshots, cues and deadline calculations use injected monotonic time. MainActor session state owns cancellable update tasks and injected platform services. Tests advance fake time without waiting.
- Audio assets are original generated PCM. The real iOS audio-session regression test caught preloading that could interrupt music. Configure playback/mixing before preparing players; release the session after preload and short cues.
- Native NavigationStack and available-space layouts preserve the session across rotation. Dynamic Type reflows mode selection and controls. One scene is explicitly configured in the generated manifest.
- On iOS 27.1+, active division regions use ArrangementView outside scrolling containers, with all workout controls in its primary region. Generic windows use size-driven panels. The SDK path compiles; physical fold behavior remains unverified.
- Acceptance review found no placeholder features, skipped tests, unsafe concurrency bypasses, or account/history/background-alert scope expansion. UI `.disabled` modifiers enforce input and round bounds; they do not disable tests.

## Research reviewed before coding

Read the full public product guides; proprietary application source was not available:

- SmartWOD: https://smartwod.app/wod-timer — mode setup, configurable formats, offline use and cues.
- Seconds: https://www.intervaltimer.com/app — large controls, readable workout display, music and cues.
- GRIT: https://gritwod.app/online-timer/ — phase controls and timestamp-derived timing. The final-rest policy follows the user's choice.

Primary engineering references:

- https://developer.apple.com/documentation/swift/continuousclock
- https://developer.apple.com/documentation/swift/adoptingswift6
- https://developer.apple.com/documentation/testing
- https://github.com/yonaskolb/XcodeGen/blob/master/Docs/ProjectSpec.md
- https://developer.apple.com/documentation/avfaudio/avaudiosession
- https://developer.apple.com/design/human-interface-guidelines/designing-for-iphone-duo
- https://developer.apple.com/videos/play/tech-talks/111461/

## Verification evidence

- RED logs in `/tmp/fitnesstimer-red-{config,engine,session,sounds,presentation}.log` show missing-feature failures before implementation. `/tmp/fitnesstimer-red-audio-platform.log` records the audio-session regression. `/tmp/fitnesstimer-red-interval-readout.log` records missing countdown presentation before its implementation.
- Latest portable run: 34 Swift Testing methods in six suites pass; parameterized cases cover all countdown seconds, both work/rest boundaries, validation and resources. Log: `/tmp/fitnesstimer-green-interval-readout.log`.
- Earlier complete gate on small iPhone SE (375 × 667 points): Debug/Release, formatting, strict lint, 30 portable tests, 31 native unit tests and five UI tests passed. Log: `/tmp/fitnesstimer-verification-small.log`.
- Earlier clean iPad mini run: 31 native unit tests and five UI tests passed. Log: `/tmp/fitnesstimer-ipad-retry.log`; result: `.build/validation/ipad-tests.xcresult`.
- Inspected all four running modes on iPhone, small phone and iPad mini using XCTest screenshots in `.build/validation/{iphone,small,ipad}-screens/`. Inspected large iPad accessibility text in `.build/validation/ipad-accessibility.png`; restored the simulator's text-size preference afterward.
- Current full gate on iPhone 17 Pro passed: Debug/Release, format check (27 files), strict lint (zero violations in 26 files), 34 portable tests, 35 native unit tests and six UI tests. No compiler warnings. Log: `/tmp/fitnesstimer-interval-verification.log`; result: `.build/Results/CB0F7A01-7FE4-45C5-9225-46470692CE6C-20261030T152005Z.xcresult`.
- The current countdown UI regression also passed separately on the small iPhone and iPad mini. Logs: `/tmp/fitnesstimer-small-countdown.log`, `/tmp/fitnesstimer-ipad-countdown.log`; results: `.build/validation/{small,ipad}-countdown-tests.xcresult`.
- Initial implementation committed as `93e0d8a` after the complete quality gate. Final archive changes only documentation; production and test sources remain identical to the verified build.

## Explicit remaining hardware validation

The installed iPhone Duo device type cannot create a simulator with either available runtime (CoreSimulator error 403, incompatible device). Do not force device-profile edits or claim fixed-size previews validate folding. Full Duo poses/transitions and physical-device sound routing/auto-lock checks remain deferred. Foreground cues are intentionally the MVP contract; no background audio/notification guarantee is made.
