# Initialize Fitness Timer

## Approved contract

Build an offline SwiftUI MVP for iOS/iPadOS 26+ with EMOM, AMRAP, manual rest countdowns, and repeating work/rest intervals. Use installed Xcode, XcodeGen, Swift 6 language mode, complete concurrency, and TDD. The installed toolchain was upgraded during implementation to Xcode 27.2 RC (27B48) / Swift 6.4.2.

Start/restart with a separate three-second preparation phase. Beep at 3, 2, 1; mark phase starts and completion with distinct sounds. Subsequent warnings occur within outgoing intervals, never lengthening EMOM. Repeating intervals finish after final work, without final rest. Pause/resume does not add preparation time. Reject invalid inputs, prevent duplicate commands/cues, and cancel obsolete tasks.

Use a pure Sendable timer engine, an explicitly MainActor observable session, an injected monotonic clock, and small injected audio/screen-awake adapters. One active session survives navigation/resizing. Keep the foreground screen awake while running; restore idle behavior otherwise. Inactive/background time continues logically, with no cues; reconcile on return without stale playback.

Use native navigation, adaptive layouts, accessible controls, large clock digits, phase labels, Dynamic Type, and safe areas. Support phone/tablet, portrait/landscape, narrow windows, and multitasking. Full Duo device/pose validation is deferred until a compatible simulator runtime is available, per the user's toolchain choice.

User design update: follow `Fitness Timer.html` and its PNG archive for the four modes and workout states. Use Barlow/Barlow Condensed, the provided charcoal/chalk/orange/blue palette, stepper setup controls, and a two-panel running view at larger widths. Native NavigationStack plus size-driven panels replace the initial generic split navigation. Include SwiftUI previews for all states, broad/compact windows, and accessibility text. Watch reference screens do not expand this initial target to watchOS.

Countdown clarification: make the outgoing interval's final three seconds explicit with a large 3, 2, 1 and a next-phase prompt, synchronized with the existing beeps. Use a distinct tone at the boundary. The final phase announces completion instead of an upcoming interval. Keep ordinary time formatting while paused.

Defaults: EMOM 60 seconds x 10; AMRAP 10 minutes; Rest 2 minutes; Intervals 30 seconds work / 30 rest x 5. Sound enabled. In-memory settings/session only; no history, saved presets, accounts, or background-alert guarantees.

## Acceptance

- Root AGENTS.md, Git, reproducible XcodeGen project, README, strict lint/formatting and verification script.
- Swift Testing coverage for timing/configuration/session behavior with controllable time and no real waits.
- XCTest UI coverage for configuring all modes, start/pause/resume/reset, AMRAP rounds and rotation.
- Debug and Release builds, all tests, strict lint and formatting pass before each commit.
- Inspect small phone, iPad mini/large iPad, narrow/landscape and accessibility layouts. Report unavailable hardware checks honestly.

## Approach

One app target plus unit/UI test targets; separate domain, timing, feature and service folders. A portable SwiftPM test harness compiles the same domain/timing sources and resources on macOS; the app has no package dependency or additional runtime module. No third-party state-management framework is used. One scene hosts one active session. iOS 27.1+ active fold regions use native ArrangementView, with all controls retained in its primary region.

Research sources and the exact public guides reviewed are in context.md and docs/research/timers.md.
