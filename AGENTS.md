# Fitness Timer development guidelines

## Working agreement

- Prefer testability, consistency, simplicity, and reversibility, in that order.
- Before coding a feature, study three comparable implementations using an internet search and at least three credible primary sources. Read the relevant public guides or source files completely and record what was studied in the task context. Do not claim to have reviewed unavailable proprietary source code.
- Use RED–GREEN–REFACTOR: add a focused failing test, run it and confirm the expected failure, implement the minimum behavior, then refactor while green. Bootstrap configuration and generated files do not need artificial tests.
- Fix failing tests; never skip, disable, or weaken them to make a build pass.
- Delete dead code. Backward compatibility and deprecation scaffolding are not required.
- Make small commits explaining why. Every commit must compile, pass all existing tests, and have zero compiler or linter warnings. New behavior requires tests.
- Keep substantial work in `plans/active/<task>/plan.md`, `context.md`, and `tasks.md`; update evidence and remaining work as you go.

## Architecture

- `project.yml` is the project source of truth. Run `xcodegen generate`; never edit the generated `.xcodeproj` manually.
- Use Swift 6 language mode and complete strict concurrency in every target and configuration. Do not use `@unchecked Sendable`, `nonisolated(unsafe)`, or concurrency-warning suppressions to bypass correctness.
- Domain and timer calculations are pure Swift value types conforming to `Sendable`. UI/session state and platform adapters are explicitly `@MainActor`.
- Derive time from an injected monotonic clock; never decrement a counter on each callback. Unit tests advance fake time without waiting.
- Keep audio and screen-awake side effects behind small injected interfaces. Test production behavior, not the existence of test doubles.
- Use native SwiftUI navigation, safe areas, size classes, and available layout space. Never infer layout from device names, fixed screen bounds, or orientation alone.
- Preserve active sessions through resizing, navigation, and display transitions. Support accessibility text, VoiceOver, and controls that remain reachable in narrow windows.

## Toolchain and verification

The current baseline is installed Xcode 27.2 RC (27B48) / Swift 6.4.2, XcodeGen 2.46.0, SwiftLint 0.64.1, and SwiftFormat 0.64.0; minimum iOS/iPadOS is 26.0. Swift's language-mode build setting is `6.0`, not the compiler's patch version.

```sh
xcodegen generate
swiftformat --lint .
swiftlint lint --strict
Scripts/verify.sh
```

`Scripts/verify.sh` regenerates the project, checks formatting/lint, builds Debug and Release, and runs all unit/UI tests. Set `SIMULATOR_NAME` to an available simulator to repeat checks on iPad or another iPhone. No signing team is required for simulator tests.

Follow the supplied HTML and PNG design references for presentation. Keep Barlow font license notices with bundled assets. SwiftUI previews live in `FitnessTimer/Features/TimerPreviews.swift`; preview adapters must never play audio or change idle-timer state. Active fold regions use the system ArrangementView on iOS 27.1+, outside scrolling containers; ordinary windows retain the size-driven layout.

Full-screen iPhone Duo validation requires Xcode 27.1+ and the matching simulator. Do not call generic resizing tests Duo-device validation. Physical-device audio, auto-lock, and unavailable device checks must be reported honestly.

## Handoffs

Give implementers concise, specific instructions grounded in inspected files. Identify proposed paths as new when they do not exist. State missing information rather than inventing repository facts. Keep user-facing explanations focused on behavior, verification, and material limitations.
