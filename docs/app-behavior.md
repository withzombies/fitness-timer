# App behavior

How FIT TMR behaves, for developers and testers. The [README](../README.md) covers building, testing and distribution.

## Workout behavior

- **EMOM:** choose an interval and rounds. The default is 60 seconds × 10.
- **AMRAP:** choose a duration and count completed rounds manually. The default is 10 minutes.
- **Rest:** repeat untimed work and timed recovery. Work counts up until you tap Start Rest; recovery counts down and automatically starts the next set. Default rest is 90 seconds. Reset ends the session.
- **Intervals:** repeat work/rest phases, ending after the final work phase. The default is 30 seconds work / 30 seconds rest × 5.

Start/restart adds a separate three-second lead-in. Every interval change shows a large **3, 2, 1** with a beep each second and a distinct start tone. These later warnings fall inside outgoing intervals, preserving workout duration. Resume continues immediately. Reset returns to the selected configuration. Sound is enabled on first launch and can be muted in the app; system output volume still applies. Sounds mix with music.

On iPhone, each cue also plays a haptic: a light tap for each countdown second, a heavy tap when the phase changes and the system success pattern at the end. Haptics are on at first launch. The haptics button next to the sound button turns them off; sound and haptics are independent, so muting sound keeps haptics. The haptics button is not shown on hardware that cannot play haptics, such as most iPads. The haptics and sound buttons sit at the top of the setup screen, with Presets and Help. Haptics play only while a workout runs in the foreground.

On iOS 27 and later the timer can fill a TV. Open Control Center, choose Screen Mirroring and pick an Apple TV or AirPlay TV, or connect a display by cable: the TV shows a full-screen timer with no controls, and the phone stays the remote. The cue sounds should play on the TV; this is not yet confirmed on a device. Keep the phone unlocked during the workout; the screen stays awake while a workout runs.

The display stays awake only while a workout runs in the foreground. On iPhone a running workout keeps going when you lock the phone or switch apps: the cues still play, and the Lock Screen, StandBy and Dynamic Island show the mode, the phase with its own countdown in orange or blue, the round and the workout's time remaining. To keep running, FIT TMR starts a HealthKit workout session; it asks for Health access once, on a launch sheet before the first workout, and never collects or saves workout data in Health. If access is declined, the cues still play, and the card keeps only the clocks the system draws (time remaining, and REST's recovery-to-work handover); the phase words wait for the app. Pausing, resetting, finishing or swiping the app away ends the session and its card. This version has no account or workout history.

## Saved settings and presets

The app stores these values on the device in its own `UserDefaults` and restores them at launch:

- the selected mode (on Apple Watch, the mode that was open);
- the last valid setup of each mode, so switching modes keeps each mode's values;
- the sound and haptics settings;
- on iPhone and iPad, the named presets.

A running or paused workout is never stored. A relaunch always starts at setup. Stored values that are damaged or outside the setup ranges are ignored, and the built-in defaults are used. Nothing leaves the device: there is no account, no network access, no iCloud sync and no tracking. The privacy manifest (`FitnessTimer/Resources/PrivacyInfo.xcprivacy`, in both apps) declares UserDefaults use with reason `CA92.1`.

On iPhone and iPad, tap the bookmark button at the top of the setup screen to open **Presets**. **Save current setup** saves the setup under a name of 1 to 30 characters; names must be unique without regard to case. Tap a preset to load it into setup, or tap **Start** to start it at once. Swipe a preset, or use its **…** menu, to rename or delete it. Presets are available only on the setup screen, not during a workout.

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

`SpanishLocalizationTests` and `WatchSpanishLocalizationTests` check Spanish text. `LanguageLayoutTests.swift`,
`WatchLanguageLayoutTests.swift` and `LongTextLayoutTests.swift` (one class per language, for parallel runs) run German, Spanish, Russian, Japanese and double-length strings and
require every control to stay on screen with button titles on one line. Other UI tests pin English through
`XCUIApplication.withCleanStore()`, so they pass whatever the simulator language is.
`Scripts/tests/test_string_catalog.py` fails when an entry lacks a reviewed translation in any language listed in
the project's known regions, or lacks that language's plural forms. `Scripts/tests/test_source_strings.py` fails
when a user-facing literal has no catalog entry.

## Help and feedback

On iPhone and iPad, the (i) button at the top of the setup screen opens **Help and Privacy**: what FIT TMR is for,
the app version, **Send Feedback** (a Mail draft to the developer with the app and iOS versions) with the address
shown for copying, the Screen Mirroring steps on iOS 27 and later, and the Support, Privacy Policy and Terms of Use
pages. On Apple Watch, Help and Privacy is at the end of the mode list and shows the About text and the pages.

## Layout and device validation

The supplied HTML and PNGs define the visual design: charcoal/chalk, orange and blue phase colors, large Barlow Condensed clocks, stepper setup, and wide workout panels. The bundled original fonts include their SIL Open Font License notices. Tap a stepper's center value to edit seconds or rounds directly; malformed and out-of-range text cannot start a workout.

Native navigation, safe areas and available-space layouts support iPhone/iPad portrait, landscape, and narrow multitasking windows. On iOS 27.1+, active fold regions use ArrangementView to keep workout controls in a usable region and show session context in the other region. Timer state belongs to the app session, not a particular layout.

Full Duo validation needs the matching iOS 27.1+ runtime, including folding and display-transition checks. Generic size checks must not be reported as Duo validation. Physical-device sound routing and auto-lock checks are also recorded separately when hardware is available.

## SwiftUI previews

Open the project, select the FitnessTimer scheme with Debug configuration, and open `FitnessTimer/Features/TimerPreviews.swift`. Show the Xcode canvas and resume previews. The 25 previews cover setup, presets, preparation, all four timer modes, both work/rest phases, interval countdowns, pause, completion, small phone, phone landscape, iPad portrait/landscape, a Duo-sized wide window, accessibility text, and the TV timer at 1920 × 1080.

The watch target has 12 additional previews in `FitnessTimerWatch/WatchPreviews.swift`. Select the FitnessTimerWatch scheme and an Apple Watch destination to use them.

Previews run the real timer engine and session with silent audio, silent haptics and a screen-awake adapter that performs no device changes. Fixed-window previews exercise layout sizes; use the actual Duo simulator for hinge behavior.

See [AGENTS.md](AGENTS.md), [the approved contract](plans/archive/initialize-fitness-timer/plan.md), and [timer research](docs/research/timers.md) for development requirements and source references.

## Apple Watch

The embedded watchOS app runs EMOM, AMRAP, Rest and Intervals independently. It shares the tested timer engine, has native setup/round controls, audible countdowns and haptic cues, and supports pause/resume/reset. Sound and haptics have separate on/off controls. On Apple Watch Series 9 and later and Ultra 2 and later, Double Tap presses the main control on each screen: Start, Pause or Resume, Add Round in AMRAP, Start Rest in Rest mode, and Edit workout at the finish. Every control also works by touch. Its colors, fonts and progress ring follow the supplied watch references. Workouts and saved settings are local to each device; there is no phone/watch syncing of sessions, settings or presets. watchOS controls display sleep; background/wrist-down time is reconciled silently when active again.
