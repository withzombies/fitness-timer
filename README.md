# Fitness Timer

An offline SwiftUI timer for CrossFit-style workouts and lifting recovery. EMOM, AMRAP, Rest, and work/rest Intervals share a three-second audible preparation countdown, large workout controls, and a deterministic monotonic timer engine.

## Requirements

- Xcode 27.2 RC (27B48) with Swift 6.4.2; iOS and watchOS 26+ simulator runtimes
- SwiftLint 0.64.1, SwiftFormat 0.64.0
- iOS/iPadOS/watchOS 26.0 or newer on devices

Install command-line tools with `brew install swiftlint swiftformat` if needed. The installed Swift compiler uses Swift 6 language mode with complete concurrency checking, approachable concurrency and member import visibility. App targets default to MainActor; tests and pure domain/timer APIs are nonisolated. Compiler warnings fail the build.

## Open and run

```sh
open FitnessTimer.xcodeproj
```

The committed project, shared schemes, `TestPlans/`, and `Configuration/` inputs are ready at checkout. Common settings live in `Shared.xcconfig`, with Debug/Release overrides. Source folders use native filesystem synchronization; phone/watch sharing is controlled by target membership exceptions.

Select the FitnessTimer scheme and an iPhone or iPad simulator. Simulator builds do not need a development team. Signing is configured for Aquilon Security, LLC (`ZHKQWG3G6W`), with bundle ID `dev.aquilon.fitnesstimer` and embedded `.watchkitapp` companion. See [Xcode Cloud setup](docs/xcode-cloud.md).

## Verify

```sh
Scripts/verify.sh
SIMULATOR_NAME='iPad mini (A17 Pro)' Scripts/verify.sh
```

Verification checks formatting and strict lint, runs portable unit tests, builds Debug and Release, and runs iOS and watchOS Swift Testing and XCTest UI tests. Build products live in ignored `.build/`. Set `SIMULATOR_ID` and `WATCH_SIMULATOR_ID` to select exact simulators; otherwise the script selects the newest available runtime for `SIMULATOR_NAME`. To format intentional changes, run `swiftformat .`; edit the committed native Xcode project directly.

Native iOS and watchOS verification run concurrently, with separate simulators and derived data; UI tests remain serial within each platform. Each run prints the paths of its platform logs and result bundles under `.build/Results/Verification-*/`. App Store screenshots and icons are generated separately; see `Marketing/AppStore/README.md`. Keep each `xcodebuild` test invocation on one destination to avoid result-finalization issues with a combined simulator matrix.

Console lines that the simulator shows when you run the app from Xcode are explained in [Simulator console lines](docs/troubleshooting/simulator-console.md). Read it before you investigate a console line.

`swift test -Xswiftc -warnings-as-errors` also runs the domain/session tests directly on macOS. The tools-6.2 portable harness uses nonisolated defaults and compiles the same sources and resources; it adds no runtime dependency to the app. Python 3 bounds each complete platform test run, including simulator startup, to 30 minutes by default (override `XCODE_TEST_TIMEOUT_SECONDS`). Individual tests retain their 10-minute test-plan limit. A timeout fails verification rather than skipping tests.

## Workout behavior

- **EMOM:** choose an interval and rounds. The default is 60 seconds × 10.
- **AMRAP:** choose a duration and count completed rounds manually. The default is 10 minutes.
- **Rest:** repeat untimed work and timed recovery. Work counts up until you tap Start Rest; recovery counts down and automatically starts the next set. Default rest is 90 seconds. Reset ends the session.
- **Intervals:** repeat work/rest phases, ending after the final work phase. The default is 30 seconds work / 30 seconds rest × 5.

Start/restart adds a separate three-second lead-in. Every interval change shows a large **3, 2, 1** with a beep each second and a distinct start tone. These later warnings fall inside outgoing intervals, preserving workout duration. Resume continues immediately. Reset returns to the selected configuration. Sound is enabled on first launch and can be muted in the app; system output volume still applies. Sounds mix with music.

On iPhone, each cue also plays a haptic: a light tap for each countdown second, a heavy tap when the phase changes and the system success pattern at the end. Haptics are on at first launch. The haptics button next to the sound button turns them off; sound and haptics are independent, so muting sound keeps haptics. The haptics button is not shown on hardware that cannot play haptics, such as most iPads. When the mode labels leave no room beside them, as on narrower phones, the haptics and sound buttons sit next to START. Haptics play only while a workout runs in the foreground.

On iOS 27 and later the timer can fill a TV. Open Control Center, choose Screen Mirroring and pick an Apple TV or AirPlay TV, or connect a display by cable: the TV shows a full-screen timer with no controls, and the phone stays the remote. The cue sounds should play on the TV; this is not yet confirmed on a device. Keep the phone unlocked during the workout; the screen stays awake while a workout runs.

The display stays awake only while a workout runs in the foreground. Switching apps or locking the screen suppresses cues, but elapsed time remains correct when you return. This version has no background alerts, account, or workout history.

## Saved settings and presets

The app stores these values on the device in its own `UserDefaults` and restores them at launch:

- the selected mode (on Apple Watch, the mode that was open);
- the last valid setup of each mode, so switching modes keeps each mode's values;
- the sound and haptics settings;
- on iPhone and iPad, the named presets.

A running or paused workout is never stored. A relaunch always starts at setup. Stored values that are damaged or outside the setup ranges are ignored, and the built-in defaults are used. Nothing leaves the device: there is no account, no network access, no iCloud sync and no tracking. The privacy manifest (`FitnessTimer/Resources/PrivacyInfo.xcprivacy`, in both apps) declares UserDefaults use with reason `CA92.1`.

On iPhone and iPad, tap the bookmark button next to START to open **Presets**. With large text or in a very narrow window, it sits next to the sound button instead. **Save current setup** saves the setup under a name of 1 to 30 characters; names must be unique without regard to case. Tap a preset to load it into setup, or tap **Start** to start it at once. Swipe a preset, or use its **…** menu, to rename or delete it. Presets are available only on the setup screen, not during a workout.

Apple Watch keeps its own settings. It has no preset screen, and the phone and the watch do not share settings or presets.

UI tests and App Store screenshot tests launch with `-inMemoryWorkoutStore`, so they start from the defaults and leave no stored values. `PersistenceTests` and `WatchPersistenceTests` use the real store on purpose to check a relaunch.

## Languages

FIT TMR runs in 11 languages on iPhone, iPad and Apple Watch: English (development language), Spanish, German,
French, Italian, Brazilian Portuguese, Russian, Japanese, Korean, and Simplified and Traditional Chinese. The
choice and its sources are in `docs/research/features/localization.md`. Both apps share one String Catalog,
`FitnessTimer/Resources/Localizable.xcstrings`. The name "FIT TMR" and the mode names EMOM and AMRAP are not
translated. Counts use each language's plural forms ("1 ronda", "2 rondas"; Russian "1 раунд", "2 раунда",
"5 раундов").

Times follow the device locale. The large clock keeps positional `m:ss` digits from Foundation's
`Duration.TimeFormatStyle`, with ASCII digits for the Barlow font. VoiceOver reads times in words
("1 minuto y 30 segundos") from `Duration.UnitsFormatStyle`. Barlow has Latin letters only, so Cyrillic and
Chinese, Japanese and Korean text uses the system font.

To run in another language, select it as the App Language in the scheme's Run options, or pass the launch
arguments, for example:

```sh
xcrun simctl launch booted dev.aquilon.fitnesstimer -AppleLanguages "(ru)" -AppleLocale ru_RU
```

`SpanishLocalizationTests` and `WatchSpanishLocalizationTests` check Spanish text. `LanguageLayoutTests`,
`WatchLanguageLayoutTests` and `LongTextLayoutTests` run German, Russian, Japanese and double-length strings and
require every control to stay on screen with button titles on one line. Other UI tests pin English through
`XCUIApplication.withCleanStore()`, so they pass whatever the simulator language is.
`Scripts/tests/test_string_catalog.py` fails when an entry lacks a reviewed translation in any language listed in
the project's known regions, or lacks that language's plural forms. `Scripts/tests/test_source_strings.py` fails
when a user-facing literal has no catalog entry.

## Layout and device validation

The supplied HTML and PNGs define the visual design: charcoal/chalk, orange and blue phase colors, large Barlow Condensed clocks, stepper setup, and wide workout panels. The bundled original fonts include their SIL Open Font License notices. Tap a stepper's center value to edit seconds or rounds directly; malformed and out-of-range text cannot start a workout.

Native navigation, safe areas and available-space layouts support iPhone/iPad portrait, landscape, and narrow multitasking windows. On iOS 27.1+, active fold regions use ArrangementView to keep workout controls in a usable region and show session context in the other region. Timer state belongs to the app session, not a particular layout.

Full Duo validation needs the matching iOS 27.1+ runtime, including folding and display-transition checks. Generic size checks must not be reported as Duo validation. Physical-device sound routing and auto-lock checks are also recorded separately when hardware is available.

## SwiftUI previews

Generate and open the project, select the FitnessTimer scheme with Debug configuration, and open `FitnessTimer/Features/TimerPreviews.swift`. Show the Xcode canvas and resume previews. The 25 previews cover setup, presets, preparation, all four timer modes, both work/rest phases, interval countdowns, pause, completion, small phone, phone landscape, iPad portrait/landscape, a Duo-sized wide window, accessibility text, and the TV timer at 1920 × 1080.

The watch target has 12 additional previews in `FitnessTimerWatch/WatchPreviews.swift`. Select the FitnessTimerWatch scheme and an Apple Watch destination to use them.

Previews run the real timer engine and session with silent audio, silent haptics and a screen-awake adapter that performs no device changes. Fixed-window previews exercise layout sizes; use the actual Duo simulator for hinge behavior.

See [AGENTS.md](AGENTS.md), [the approved contract](plans/archive/initialize-fitness-timer/plan.md), and [timer research](docs/research/timers.md) for development requirements and source references.

## Apple Watch and Xcode Cloud

The embedded watchOS app runs EMOM, AMRAP, Rest and Intervals independently. It shares the tested timer engine, has native setup/round controls, audible countdowns and haptic cues, and supports pause/resume/reset. Sound and haptics have separate on/off controls. On Apple Watch Series 9 and later and Ultra 2 and later, Double Tap presses the main control on each screen: Start, Pause or Resume, Add Round in AMRAP, Start Rest in Rest mode, and Edit workout at the finish. Every control also works by touch. Its colors, fonts and progress ring follow the supplied watch references. Workouts and saved settings are local to each device; there is no phone/watch syncing of sessions, settings or presets. watchOS controls display sleep; background/wrist-down time is reconciled silently when active again.

`Scripts/verify.sh` checks both platforms and requires both simulator runtimes. To choose a watch, set `WATCH_SIMULATOR_NAME` (default `Apple Watch Series 12 (42mm)`) or `WATCH_SIMULATOR_ID`. Xcode Cloud uses `ci_scripts/ci_post_clone.sh` to run source checks; committed shared schemes expose all native tests. Follow [the exact cloud workflow configuration](docs/xcode-cloud.md) to complete account/repository onboarding and run the signed archive.

Local TestFlight and App Store delivery is available when Cloud compute is exhausted; see [local distribution](docs/local-distribution.md) for signing, commands, verification artifacts and the Cloud build-number handoff.
