# Context

## Repository facts

- `TimerSession` derives time from an injected monotonic clock and keeps its update loop while `BackgroundRunning.isRunning`; haptics and screen-awake stay foreground only.
- `Package.swift` compiles only `Domain`, `Persistence` and `Timing` for the macOS harness and excludes `LiveActivity`; ActivityKit, HealthKit and UIKit code lives in `Services/`, `LiveActivity/`, `Features/` or the widget target.
- iOS-only files are watch membership exceptions; the widget target lists the shared files it compiles.
- UI tests and screenshot runs pass `-skipBackgroundAccessPrompt` through `XCUIApplication.localized()`.
- Diagnostics log to subsystem `dev.aquilon.fitnesstimer`, category `background`, at notice level, so `sudo log collect --device` keeps them. Use `/usr/bin/log` in zsh.

## Device evidence (owner's iPhone 15 Pro Max)

- iOS did not redraw the card at its stale date, on the Lock Screen or the Always-On display; the REST handover and the "phase countdown reads 0:00" design follow from this.
- The Always-On display shows timer seconds on the device; the simulator's "minutes and --" view is a simulator artifact.
- `Text(timerInterval:pauseTime:)` kept counting while paused (simulator); paused clocks are text.
- Audio alone: the process stayed running in the background, but `liveactivitiesd` refused the card update: "Process is only playing background media so is forbidden to update activity".
- HealthKit session (2026-11-02, no debugger, Intervals 10 s / 30 s × 5, locked): the session started 3 s after Start; all nine background card updates were accepted ("doing more than playing background media so is permitted to update activity"); the session ended with the workout and iOS suspended the app 21 s later. healthd saved no workout or samples. healthd still starts a Core Motion workout during the session and sends a `BMHealthWorkout` event to Biome at the end.
- Swiping the app away during a workout removes the card; the launch Health sheet appeared and worked (owner).

## Sources

- https://developer.apple.com/documentation/healthkit/building-a-workout-app-for-iphone-and-ipad
- https://developer.apple.com/documentation/healthkit/running-workout-sessions
- https://developer.apple.com/videos/play/wwdc2025/322/
- https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities
- https://developer.apple.com/design/human-interface-guidelines/live-activities
