# Context

Reviewed public behavior guides: [GymNext](https://www.gymnext.co.uk/pages/help) Sets with Rest and configuration/running sections; [TimerStar](https://timerstar.com/gym-set-timer) complete guide, manual work → Start Rest; [Boostcamp](https://www.boostcamp.app/features/rest-timer) complete rest-timer guide. These are public guides, not proprietary source.

Core: WorkoutConfiguration, WorkoutDraft, TimerEngine, TimerSession, TimerReadout. UI: Features and FitnessTimerWatch. Baseline portable suite: 34 passing. Existing uncommitted shared schemes must be preserved.

## Implementation evidence

RED: portable build failed because TimerSession.startRest did not exist. GREEN: 37 portable tests pass; strict lint reports zero violations. Configuration uses restSeconds and absent totalSeconds; snapshots have absent deadlines during manual work. The engine records the latest rest start as a Sendable elapsed Duration; session actions compare actual snapshots for cues.

Full initial Scripts/verify.sh passed Debug/Release and unit/UI tests for iOS and watchOS. Final Scripts/verify.sh rerun exited 0 after expanded phone cycle coverage: formatting and strict lint clean, Python tests and 37 portable tests passing, Debug/Release builds and 39 native unit tests on each platform passing, all six phone UI tests and all three watch UI tests passing. Both UI journeys cover manual work → timed recovery → automatic work, pause/resume and reset. Generic resizing test is not Duo validation; physical audio/auto-lock and manual accessibility-size checks were not performed.

Verification regenerated shared schemes, replacing pre-existing uncommitted edits. Their original contents were not backed up; the user was informed.

## Minimal screen copy refinement

User requested minimal AMRAP and other mode screens. Removed setup helper summaries on phone/watch and timer footer captions; shortened round-button instructions to ROUNDS + / +. Timer values, phase labels, countdown warnings, controls and accessibility labels remain. This is a copy-only removal; existing functional/UI coverage verifies the screens. Scripts/verify.sh exited 0: formatting/lint clean, portable and native unit suites passing, Debug/Release builds and all phone/watch UI tests passing.
