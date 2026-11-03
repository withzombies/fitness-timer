# Live Activities and Dynamic Island

Status: merged to `main`, 2026-11-02. Open checks are in [tasks.md](tasks.md); evidence is in [context.md](context.md).

## Design

The iPhone workout appears on the Lock Screen, in StandBy, in the Dynamic Island, and as the small copy in the Apple Watch Smart Stack and CarPlay. A running workout keeps going while the phone is locked or another app is in front, so the card follows every phase and the cues play.

### Card

- Large clock: the workout's time remaining (REST: the phase clock). The phase name sits beside its own countdown in orange (work) or blue (rest), with the round below.
- Compact and minimal Dynamic Island: the mode symbol (a dumbbell in REST; a pause symbol while paused) and the interval countdown in its phase colour.
- REST hands over by itself: the large clock counts the recovery down to 0:00, and a Work line counts up from the same moment. Both are interval timers (`Text(timerInterval:)`), which keep their seconds on the Always-On display; a date timer (`style: .timer`) there reads "<1 minute" over two lines.
- Paused clocks are plain text. Every system timer has a bounded width.
- Completion keeps a "Complete" card for 5 minutes; reset removes it at once; swiping the app away during a workout removes it.
- If the system redraws the card after its stale date, the card drops the phase line and keeps the workout clock.

### Background runtime

- `WorkoutKeepAlive` starts an HealthKit workout session with no workout builder, so nothing is collected or saved to Health; trainers run workouts they are not doing themselves.
- The cue player holds the audio session for the whole workout and loops silence between cues, so cues play while locked.
- A short background task covers the moment the app leaves the screen and ends once the session runs.
- Pause, reset, completion and termination end the session and release the audio. An audio interruption switches the hold on again when it ends.
- Health access is asked once on a launch sheet before the first workout. If it is declined, the cues still play and the card keeps only the system clocks.

### Platform facts behind the design (device logs, see context.md)

- iOS does not redraw a Live Activity at its stale date, so the card must not depend on it.
- iOS refuses Live Activity updates from an app that only plays background media; a workout session is a reason it accepts.
- `Text(timerInterval:pauseTime:)` does not stop at the pause time on the card.
- An unbounded system timer blanks the card.

## Architecture

- `FitnessTimer/Timing/WorkoutActivityState.swift`: dated card content from date-free `WorkoutProgress`.
- `FitnessTimer/Domain/WorkoutActivityDisplay.swift`: what each presentation shows; pure and tested.
- `TimerSession` reports phase, pause, completion and reset once each to `WorkoutActivityControlling`, and starts or ends `BackgroundRunning`.
- `FitnessTimer/Services/LiveActivityController.swift`: ActivityKit requests, timestamped updates and ends.
- `FitnessTimer/Services/WorkoutKeepAlive.swift`, `HealthWorkoutAccess.swift`, `AudioCuePlayer.hold()` and `release()`: background runtime and access.
- `FitnessTimer/Timing/BackgroundAccessPrompt.swift`, `Features/BackgroundAccessSheet.swift`: launch sheet.
- `FitnessTimerWidgets/`: the extension; it compiles only the files listed in its exception set.
- Configuration: `NSSupportsLiveActivities`, `UIBackgroundModes` `audio`, the HealthKit entitlement and the Health usage texts (`InfoPlist.xcstrings`).

## Next

- Pause/Resume button on the card (needs App Intents; remove `LM_SKIP_METADATA_EXTRACTION`).
- App Review notes for guidelines 2.5.1 (workout session without saving) and 2.5.4 (audio mode), with a screen recording of cues and the card while locked.
