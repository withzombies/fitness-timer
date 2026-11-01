# Now
- Product owner: approve the design idea (display for everyone, runtime only with "Record as workout") and the physical-iPhone check for slice 4.
- Read Emoji Rangers and GymTimerPro completely; record what was learned in context.md.

# Next — slice 1, display
- RED/GREEN `WorkoutActivityState` for EMOM, AMRAP, Intervals, REST, lead-in, last phase and paused.
- RED/GREEN `WorkoutActivityControlling` calls from `TimerSession` (only on phase, status or rest change).
- Add the `FitnessTimerWidgets` target, attributes, controller, presentations, stale state; `NSSupportsLiveActivities`.
- Simulator checks on iOS 26.5 and 27.2; update `live-activities.md`.

# Later
- Slice 2: running-session persistence and restore.
- Slice 3: remove `LM_SKIP_METADATA_EXTRACTION`; Pause/Resume `LiveActivityIntent` and the card button.
- Slice 4: Record as workout, background loop and cues, Health save, recovery, policy documents, device check.

# Blocked
- Slice 4 release: needs one physical-iPhone check.

# Done
- 2026-11-01: reviewed and replaced the earlier plan (see context.md).
