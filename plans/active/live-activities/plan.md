# Live Activities and Dynamic Island

Status: proposed redesign, 2026-11-01. Replaces the untracked `plans/active/background-live-activity-review/` plan. That plan required automatic phase changes while locked and also excluded the only supported mechanism for them, so its release gate could never pass. See [context.md](context.md) for the evidence.

## Design idea

Separate the display from the background runtime.

1. **Display (everyone, no permission).** A Live Activity shows the iPhone workout on the Lock Screen, in the Dynamic Island, in StandBy, in CarPlay and in the Apple Watch Smart Stack. The system draws the moving digits. The app changes the words only when it runs. While the app is suspended, the card marks itself out of date at the next boundary and never shows a wrong phase as fresh.
2. **Runtime (opt-in "Record as workout").** An iOS 26 HealthKit workout session keeps the app running while locked. This is Apple's documented iPhone pattern (sample "Building a workout app for iPhone and iPad"). The app updates the card at every boundary and plays its own cues. The card never goes out of date. The workout is saved to Health, which is the real user benefit that justifies the session.

There is no hidden release gate. Each slice ships when its own checks pass and claims only what it does.

## Rejected alternatives

| Alternative | Why rejected |
| --- | --- |
| Scheduled content updates | No such API. ActivityKit (iOS 27.2 SDK) has `update`, `end` and a scheduled *start* only. |
| Compute the phase from `Date()` in the widget view | The system renders the card on content updates and staleness, not on a clock. The result is not reliable. |
| Local notifications as the cue channel | They cannot change the card. The 64-request limit fails long workouts (Intervals up to 198 boundaries). Separate feature: [background cues](../../../docs/research/features/background-cues.md). |
| AlarmKit per phase | Each alarm needs a tap to dismiss. It does not suit automatic progression. |
| Push updates | No server. The app must work offline in a gym. |
| Silent audio keep-alive | App Review 2.5.4. |
| Health permission for every workout | Basic timers must work without Health. |

## Product decisions

- Start the Live Activity with every workout Start, on iPhone and iPad. Turn it off with the system per-app switch. There is no in-app switch in version 1; the app has no settings screen today.
- One control: explicit Pause and Resume intents. Start Rest, Reset, Skip and round editing stay in the app.
- Reset ends the card at once. Completion ends it with a "Complete" summary, removed after 5 minutes.
- The watch app stays independent. The Smart Stack copy is the iPhone session; never imply synchronization.
- "Record as workout" is off by default and remembered per mode. It is offered in every mode. REST mode records as traditional strength training (this reverses the earlier HealthKit research note; a lifting session is real exercise).
- Version 1 has no Live Activity alert sounds. With recording on, the app's own cues are the only sound.
- A running workout survives app termination: the session is persisted and restored at launch. This replaces the "in memory only" rule.

## Presentation

Reuse `TimerTheme` colours and Barlow fonts. Show the phase as a word, never as colour alone. Draw every clock with `Text(timerInterval:pauseTime:countsDown:showsHours:)`. Format durations with Foundation styles. Respect Reduce Motion and the Always-On display (`isLuminanceReduced`).

| Surface | Content |
| --- | --- |
| Lock Screen, StandBy, expanded Island | Mode, phase word with its own countdown ("Work 0:22"), `Round 3 of 10`, large "Time remaining" workout countdown (REST: the phase clock), Pause/Resume (slice 3). No "next phase" line in version 1. |
| Compact Island | Leading: mode symbol, or a pause symbol; never a phase colour, which cannot show that it is out of date. Trailing: workout countdown (REST: phase clock). |
| Minimal, limited width | Workout countdown; it must fit a 28 pt circle. |

The card is on screen only while the app is not in front, which means the app is suspended. In the iOS 26.5 simulator the system did not redraw the card at its stale date, so the design does not depend on it: the large clock is the one the system keeps right, and the phase countdown reads 0:00 after its boundary, which marks the phase line as ended. The stale state below is kept for systems that do redraw.
| Smart Stack, CarPlay (`.small`) | Phase word and countdown. No controls in CarPlay. |

| State | Display |
| --- | --- |
| Get ready | "Get ready" and the 3-second lead-in. |
| Running, fresh | As above. Stale date = next boundary. |
| Out of date (app suspended, not recording) | Hide the phase word, round and phase countdown. Show "Open FIT TMR to update" and the workout countdown. For the last phase, show "Complete" instead. REST mode recovery: show Work counting up from the recovery end, which stays right until the athlete acts. |
| Paused | "Paused", frozen times, Resume button. No stale date. |
| Complete / Reset | As in product decisions. |
| Over 8 hours | The system ends the card. The app cannot restart it from the background. The in-app timer is not affected. Document it; do not work around it. |

## Architecture

- `FitnessTimer/Timing/WorkoutActivityState.swift` (new): a pure, `nonisolated`, `Sendable`, `Codable`, `Hashable` value. It holds the phase, round, total rounds, next phase, phase interval (`Date` range, `nil` for REST work count-up), work start (REST count-up), workout end, paused remaining values, and stale date. It is built from `TimerSnapshot`, the configuration, the status and `now: Date`. It compiles in the macOS harness and on the watch. Move `TimerPhase` into its own file if the widget target needs it without `TimerEngine`.
- `FitnessTimer/LiveActivity/WorkoutActivityAttributes.swift` (new): `ActivityAttributes` with `mode` and `typealias ContentState = WorkoutActivityState`. App and widget targets only; add it to the watch membership exceptions. `Package.swift` lists only `Domain`, `Persistence` and `Timing`, so it is excluded automatically.
- `WorkoutActivityControlling` (new `@MainActor` protocol in `TimerDependencies.swift`): `show(_:)`, `end(_:)`. `TimerSession` calls it only when the phase index, status or rest start changes, never on the 50 ms tick. The watch, previews and tests inject a no-op or a recorder.
- `FitnessTimer/Services/LiveActivityController.swift` (new, iOS only): adapts the protocol to `Activity.request`, `update` and `end`. Ends leftover activities at launch unless they match the restored session.
- `FitnessTimerWidgets/` (new target `FitnessTimerWidgets`, bundle ID `dev.aquilon.fitnesstimer.widgets`, `Configuration/FitnessTimerWidgets-Info.plist` new): `ActivityConfiguration`, `DynamicIsland`, `.supplementalActivityFamilies([.small])`. It needs the catalog, the theme and the fonts in its own bundle.
- Session persistence: new `WorkoutStoreKey.runningSession`, holding the configuration, status, wall-clock resume anchor (`Date`), accumulated elapsed time, rest start, counted rounds, session ID and revision. Restore it in `FitnessTimerApp.init`. Monotonic time stays authoritative inside one process; `Date` is used only across launches and for the card.
- Intents: `PauseTimerIntent` and `ResumeTimerIntent` conform to `LiveActivityIntent`. Compile them into both the app and the widget target; `perform()` runs in the app. They carry the session ID and ignore other sessions. Remove `LM_SKIP_METADATA_EXTRACTION` from `Configuration/Shared.xcconfig`.
- Recording (slice 4): `WorkoutRecording` protocol plus `FitnessTimer/Services/HealthKitWorkoutRecorder.swift` (new). `UIApplicationDelegateAdaptor` for `shouldHandleActiveWorkoutRecovery`. `UIBackgroundModes`: `audio` for the cues (verify on device whether HealthKit also needs `workout-processing` on iPhone; Apple's iOS sample lists only `processing`). HealthKit entitlement, usage strings, privacy manifest and App Store label.
- Background loop (slice 4): while recording and not in the foreground, `TimerSession` sleeps until the next event from a new pure `TimerEngine.nextEvent(after:)` (next countdown second or boundary), not every 50 ms. Sound plays; haptics and screen awake stay foreground only. `scenePhase == .inactive` (Control Center, Notification Center) is not treated as background while recording.

## Slices

Each slice uses RED, GREEN, REFACTOR, passes `swiftformat --lint .`, `swiftlint lint --strict` and `Scripts/verify.sh`, and is its own commit series.

1. **Display.** State value, protocol, controller, attributes, widget target, all presentations and states, stale handling. No buttons. Ships with simulator evidence: it claims only display.
2. **Persistence.** Persist and restore the running session. Tests: restore while running and paused, clock change across launches (negative interval is clamped), a completed session is not restored.
3. **Pause/Resume on the card.** Intents, build setting, button. Tests: pause and resume through the intent, an obsolete session ID, the same intent twice.
4. **Record as workout.** Recorder, setup switch, permission flow, background loop and cues, Health save/discard, crash recovery. Changes AGENTS.md, README.md and the research documents. Release needs one physical-iPhone check (see context.md); simulator evidence cannot show background runtime.

## Verification

- Unit: fake-clock tests for state building (EMOM, AMRAP, Intervals, REST, lead-in, last phase, paused), controller call counts, persistence, intents, `nextEvent(after:)`, recorder calls (fake).
- Simulator, iPhone 17 Pro, iOS 26.5 and 27.2: every presentation; lock the simulator and confirm the stale state appears at the boundary; Pause from the Lock Screen and reopen; CarPlay window; German, Russian and Japanese for clipping; larger accessibility text.
- Physical iPhone (slice 4 only): locked 10-round Intervals with recording on, cues and card update at each boundary, music playing, Health permission denied, Low Power Mode, force quit and recovery. Report anything not checked.
