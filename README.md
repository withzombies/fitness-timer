# Fitness Timer

An offline SwiftUI timer for CrossFit-style workouts and lifting recovery. EMOM, AMRAP, Rest, and work/rest Intervals share a three-second audible preparation countdown, large workout controls, and a deterministic monotonic timer engine.

## Requirements

- Xcode 27.2 RC (27B48) with Swift 6.4.2; an iOS 26+ simulator runtime
- XcodeGen 2.46.0, SwiftLint 0.64.1, SwiftFormat 0.64.0
- iOS/iPadOS 26.0 or newer on devices

Install command-line tools with `brew install xcodegen swiftlint swiftformat` if needed. The installed Swift compiler uses Swift 6 language mode with complete concurrency checking. Compiler warnings fail the build.

## Generate and run

```sh
xcodegen generate
open FitnessTimer.xcodeproj
```

Select the FitnessTimer scheme and an iPhone or iPad simulator. Simulator builds do not need a development team. For physical devices, select your own signing team and a unique bundle identifier in `project.yml`, then regenerate.

## Verify

```sh
Scripts/verify.sh
SIMULATOR_NAME='iPad mini (A17 Pro)' Scripts/verify.sh
```

Verification regenerates the project, checks formatting and strict lint, runs portable unit tests, builds Debug and Release, and runs iOS Swift Testing and XCTest UI tests. Build products live in ignored `.build/`. Set `SIMULATOR_ID` to select an exact simulator; otherwise the script selects the newest available runtime for `SIMULATOR_NAME`. To format intentional changes, run `swiftformat .`; never edit the generated Xcode project.

Test result bundles, including screenshots of all running modes, are preserved under `.build/Results/`. Run device destinations separately to avoid Xcode's result-finalization issues with a combined simulator matrix.

`swift test -Xswiftc -warnings-as-errors` also runs the domain/session tests directly on macOS. The portable harness compiles the same sources and resources; it adds no runtime dependency to the app. Python 3 bounds simulator startup during verification (180 seconds by default; override `XCODE_TEST_TIMEOUT_SECONDS`). A timeout fails verification rather than skipping tests.

## Workout behavior

- **EMOM:** choose an interval and rounds. The default is 60 seconds × 10.
- **AMRAP:** choose a duration and count completed rounds manually. The default is 10 minutes.
- **Rest:** start a recovery countdown between lifting sets. The default is 2 minutes.
- **Intervals:** repeat work/rest phases, ending after the final work phase. The default is 30 seconds work / 30 seconds rest × 5.

Start/restart adds a separate three-second lead-in. Every interval change shows a large **3, 2, 1** with a beep each second and a distinct start tone. These later warnings fall inside outgoing intervals, preserving workout duration. Resume continues immediately. Reset returns to the selected configuration. Sound is enabled initially and can be muted in the app; system output volume still applies. Sounds mix with music.

The display stays awake only while a workout runs in the foreground. Switching apps or locking the screen suppresses cues, but elapsed time remains correct when you return. This version has no background alerts, account, history, or saved presets. Settings and sessions are kept in memory and are lost when the process ends.

## Layout and device validation

The supplied HTML and PNGs define the visual design: charcoal/chalk, orange and blue phase colors, large Barlow Condensed clocks, stepper setup, and wide workout panels. The bundled original fonts include their SIL Open Font License notices. Tap a stepper's center value to edit seconds or rounds directly; malformed and out-of-range text cannot start a workout.

Native navigation, safe areas and available-space layouts support iPhone/iPad portrait, landscape, and narrow multitasking windows. On iOS 27.1+, active fold regions use ArrangementView to keep workout controls in a usable region and show session context in the other region. Timer state belongs to the app session, not a particular layout.

Full Duo validation needs the matching iOS 27.1+ runtime, including folding and display-transition checks. Generic size checks must not be reported as Duo validation. Physical-device sound routing and auto-lock checks are also recorded separately when hardware is available.

## SwiftUI previews

Generate and open the project, select the FitnessTimer scheme with Debug configuration, and open `FitnessTimer/Features/TimerPreviews.swift`. Show the Xcode canvas and resume previews. The 18 previews cover setup, preparation, all four timer modes, both work/rest phases, interval countdowns, pause, completion, small phone, phone landscape, iPad portrait/landscape, a Duo-sized wide window, and accessibility text.

Previews run the real timer engine and session with silent audio and a screen-awake adapter that performs no device changes. Fixed-window previews exercise layout sizes; use the actual Duo simulator for hinge behavior.

See [AGENTS.md](AGENTS.md), [the approved contract](plans/archive/initialize-fitness-timer/plan.md), and [timer research](docs/research/timers.md) for development requirements and source references.
