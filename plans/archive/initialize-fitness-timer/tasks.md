# Implementation backlog

## Now

None. The approved MVP is implemented and verified within the recorded device-validation limits.

## Next

No additional MVP features.

## Later

- Full-screen Duo/device-pose checks when a compatible simulator runtime is available.
- Physical-device audio and idle-timer checks when hardware is available.

## Blocked

None. Updating Xcode resolved simulator test execution. Unavailable hardware validation is explicitly deferred above.

## Done

- [x] Inspect the empty workspace, research three comparable products, and obtain product/toolchain decisions.
- [x] Bootstrap Git, AGENTS.md, declarative project, documentation and validation scripts.
- [x] Observe missing configuration/engine/session/presentation APIs fail before implementation.
- [x] Implement configuration, deterministic engine, session and presentation; 34 Swift Testing methods pass through the portable harness.
- [x] Add bundled original PCM sounds, audio service, screen-awake service and adaptive SwiftUI interface.
- [x] Follow the supplied HTML/PNG design; bundle licensed fonts and original sounds.
- [x] Add 18 SwiftUI previews with silent services, covering workout states, countdowns and adaptive layouts.
- [x] Resolve platform audio mixing with a failing regression test and minimal production fix.
- [x] Verify all four modes on iPhone, small phone and iPad; inspect large iPad accessibility layout.
- [x] Configure one scene and compile native ArrangementView handling for active Duo divisions.
- [x] Show 3, 2, 1 before each interval, with beeps and a next-phase prompt; verify both work/rest and EMOM boundaries using controllable time.
- [x] Pass the complete iPhone quality gate: Debug/Release, strict concurrency, formatting, zero lint/compiler warnings, 35 native unit tests and six UI tests.
- [x] Pass the new countdown UI flow separately on small iPhone and iPad mini.
- [x] Review acceptance checks and anti-goals, record validation limits, and commit the initialized app (`93e0d8a`).
- [x] Archive the completed task directory with its research, contract and verification evidence.
