# FIT TMR

An offline workout timer for iPhone, iPad and Apple Watch. It has four modes (EMOM, AMRAP, Rest and work/rest
Intervals), big numbers, an audible 3‑2‑1 countdown and haptic cues. It needs no account and collects no data.

**[Download FIT TMR 1.0.0 on the App Store](https://apps.apple.com/us/app/fit-tmr/id6828951924)**.

## Features

- **Four modes:** EMOM, AMRAP (manual round counter), Rest (untimed work, then timed recovery) and Intervals.
- **Cues:** a three-second lead-in and a 3‑2‑1 countdown with sounds and iPhone haptics. Sound and haptics have
  separate switches.
- **Timing:** a monotonic timer engine, so elapsed time stays correct after pause, rotation, resizing and app
  switches.
- **Lock Screen:** on iPhone, a running workout keeps going while the phone is locked. The cues still play, and a
  Live Activity on the Lock Screen and in the Dynamic Island shows the phase, the round and the time remaining.
- **Presets** on iPhone and iPad. Each device remembers its last setup.
- **Apple Watch app:** it runs its own workouts, and supports Double Tap on Series 9 / Ultra 2 or later.
- **TV mode:** on iOS 27 or later, Screen Mirroring shows a full-screen timer while the phone stays the remote.
- **11 languages**, Dynamic Type, VoiceOver, narrow windows, iPad multitasking and folding iPhone layouts.
- **Help and Privacy** screen (the (i) button) with About, Send Feedback and the support, privacy and terms pages.

Detailed behavior is in [docs/app-behavior.md](docs/app-behavior.md).

## Requirements

| Tool | Version |
| --- | --- |
| Xcode | 27.2 RC (27B48), Swift 6.4.2 |
| Simulator runtimes | iOS 27.2 and watchOS 27.2 (both are needed to verify) |
| SwiftLint / SwiftFormat | 0.64.1 / 0.64.0 (`brew install swiftlint swiftformat`) |
| Devices | iOS, iPadOS and watchOS 26.0 or later |
| Distribution only | Python 3 with `PyJWT[crypto]==2.15.1`, an App Store Connect API key |

## Getting started

```sh
git clone https://github.com/withzombies/fitness-timer.git
cd fitness-timer
open FitnessTimer.xcodeproj
```

Select the **FitnessTimer** scheme and an iPhone or iPad simulator, then run. Simulator builds need no signing team.
**FitnessTimerWatch** runs the watch app. The project, shared schemes, `TestPlans/` and `Configuration/` are
committed, so there is nothing to generate.

## Development

| Path | Contents |
| --- | --- |
| `FitnessTimer/` | iOS app: `App`, `Domain`, `Timing`, `Persistence`, `Services`, `Features`, `Resources` |
| `FitnessTimerWatch/` | Watch app; it reuses the domain, timing, theme and audio sources |
| `FitnessTimerWidgets/` | Widget extension that draws the iPhone Live Activity |
| `FitnessTimerTests/` | Swift Testing unit tests (shared by both platforms and the Swift package harness) |
| `FitnessTimerUITests/`, `FitnessTimerWatchUITests/` | XCTest UI tests |
| `UITestSupport/` | Launch and wait helpers shared by both UI-test targets |
| `Configuration/`, `TestPlans/` | Shared build settings, Info.plists and the five test plans |
| `Scripts/` | Verification, distribution, icon and screenshot tools, with their Python tests |
| `Design/`, `Marketing/AppStore/` | Design references and App Store assets and listing copy |
| `docs/`, `plans/` | Guides, feature research and task records |

The rules for contributors and agents (concurrency, localization, testing) are in [AGENTS.md](AGENTS.md).
Previews are in `FitnessTimer/Features/TimerPreviews.swift` and `FitnessTimerWatch/WatchPreviews.swift`.

Format and lint before you commit:

```sh
swiftformat .                # or: swiftformat --lint .
swiftlint lint --strict
```

## Testing

```sh
Scripts/verify.sh                                   # the full gate
swift test -Xswiftc -warnings-as-errors             # domain and session tests on macOS, in seconds
python3 -m unittest discover -s Scripts/tests       # script tests
```

`Scripts/verify.sh` checks formatting and strict lint, and runs the Python and portable Swift tests. It then builds
Release and runs every iOS and watchOS unit and UI test. The two platforms run at the same time, each with its own
simulator and derived data. iOS test classes run in parallel on clones of the simulator, and xcodebuild chooses
the number of workers. The watch uses one worker, so it finishes last and sets the total time. Logs and
`.xcresult` bundles go to `.build/Results/Verification-*/`.

| Variable | Use |
| --- | --- |
| `SIMULATOR_NAME` / `SIMULATOR_ID` | iOS destination (default: iPhone 17 Pro) |
| `WATCH_SIMULATOR_NAME` / `WATCH_SIMULATOR_ID` | watch destination (default: Apple Watch Series 12 (42mm)) |
| `UI_TEST_WORKERS` / `WATCH_UI_TEST_WORKERS` | parallel workers per platform (default: automatic for iOS, 1 for the watch, whose UI taps miss under heavy load) |
| `XCODE_TEST_TIMEOUT_SECONDS` | outer limit for each platform's test run (default 1800) |

UI tests start the app with `XCUIApplication.withCleanStore()`. It uses in-memory settings and runs the timer ten
times faster (`-uiTestClockScale 10`), so tests do not wait out real lead-ins. Tests that check the lead-in itself
pass `fastClock: false`. Each slow test is its own class, so workers can share the load. The Double Tap UI tests
(`WatchDoubleTapTests`) need a Series 9 or later watch, because the simulator cannot send Double Tap. The
`FitnessTimerWatch` test plan leaves them out. Run them on a paired watch with the `FitnessTimerWatchDevice` plan.

App Store screenshots are not part of verification. Make them on demand with `Scripts/store_screenshots.sh` (see
[Marketing/AppStore/README.md](Marketing/AppStore/README.md)). Make icons with `python3 Scripts/store_assets.py icons`.

## Distribution

FIT TMR is published by Aquilon Security, LLC (team `ZHKQWG3G6W`, bundle ID `dev.aquilon.fitnesstimer`, its
`.watchkitapp` companion and its `.widgets` extension). App Store Connect app ID: `6828951924`.

### TestFlight and App Store from this Mac

Use `Scripts/distribute.py` with an App Store Connect API key: set `APPSTORE_CONNECT_API_KEY_ID` and
`APPSTORE_CONNECT_ISSUER_ID`, and keep the `.p8` file under `~/.appstoreconnect/`. Commit first, because `build`
refuses a dirty tree.

```sh
python3 Scripts/distribute.py build                                   # verify, archive, sign, export
python3 Scripts/distribute.py upload    --manifest .build/distribution/<sha>-<build>/manifest.json
python3 Scripts/distribute.py external  --manifest …                  # Beta App Review + both tester groups
python3 Scripts/distribute.py app-store --manifest …                  # submit for App Review
```

- `build` runs `Scripts/verify.sh` on a snapshot of the commit. It chooses the next build number above every
  uploaded build and every Xcode Cloud run.
- `upload` validates the IPA, waits for processing, saves `TestFlight/WhatToTest.en-US.txt` as the tester notes and
  adds the build to Internal Testers.
- `external` sends the build to Beta App Review and adds it to Internal Testers and External Testers.
- `app-store` attaches the build to the prepared version and submits it. The release is automatic after approval.

Keep the whole `.build/distribution/<sha>-<build>/` folder: it is the record of the release. Details, resuming
and troubleshooting are in [docs/local-distribution.md](docs/local-distribution.md).

### Tags

Xcode Cloud reads the current US App Store version for each delivery archive and uses the next major
version for the app, watch companion, and widget. While `1.0.0` is live, TestFlight builds use `2.0.0` with
different build numbers. For an App Store release, use that next major version in both App Store Connect
and the release tag, for example `release-2.0.0`. For local distribution, set the matching
`MARKETING_VERSION` in [Configuration/Shared.xcconfig](Configuration/Shared.xcconfig) before archiving.

After preparing the matching App Store Connect version, tag the exact commit for release. Branch pushes and
all tags start the Xcode Cloud External TestFlight workflow. A `release-*` tag also starts the Cloud App Store
Release workflow and `.github/workflows/app-store-release.yml`. Use `build-<number>` to record the exact commit
in a completed build's manifest.

### Xcode Cloud

The Cloud workflows (Internal, External TestFlight and App Store Release) are described in
[docs/xcode-cloud.md](docs/xcode-cloud.md). Before Cloud delivers again, set its **Next Build Number** above the
highest local upload. Each upload prints its minimum next value.

### Store listing

Listing copy, screenshots, the privacy policy, and terms are in [Marketing/AppStore](Marketing/AppStore/).

## Localization

FIT TMR is translated into English, Spanish, German, French, Italian, Brazilian Portuguese, Russian, Japanese,
Korean, and Simplified and Traditional Chinese. Both apps share
`FitnessTimer/Resources/Localizable.xcstrings`. Every user-visible string, including accessibility text, needs a
reviewed, idiomatic translation in every language (and plural forms for counts).
`Scripts/tests/test_string_catalog.py` and `test_source_strings.py` enforce this.

## Privacy

The app collects no data (App Store: **Data Not Collected**). Settings and presets stay in the app's
`UserDefaults` on each device. On iPhone and iPad, the app asks once for Health access, so that a workout session keeps
the timer running while the device is locked. It reads nothing from Health and never saves a workout there. If you
decline, the cues still play. There is no network access, sync or analytics. The privacy manifest is
`FitnessTimer/Resources/PrivacyInfo.xcprivacy`.

## Support and feedback

- In the app: **(i) → Send Feedback**
- Email: <ryan@aquilon.dev>
- Web: <https://www.aquilon.dev/fittmr/> ([privacy](https://www.aquilon.dev/fittmr/privacy/),
  [terms](https://www.aquilon.dev/fittmr/terms/))

## License

Copyright © 2026 Aquilon Security, LLC.

Fitness Timer is licensed under the [Apache License, Version 2.0](LICENSE).

The Barlow fonts are licensed under the SIL Open Font License, Version 1.1. See the notices
in [FitnessTimer/Resources/Fonts](FitnessTimer/Resources/Fonts/) and [Design/Fonts](Design/Fonts/).
