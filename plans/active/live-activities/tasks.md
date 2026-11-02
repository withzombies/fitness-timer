# Now
- Slice 1 review: check the presentations on a physical iPhone (StandBy, Always-On, Watch Smart Stack) when one is available.
- Merge condition (owner, 2026-11-01): background runtime must ship before `live-activities-display` merges to `main`. Until then the island's interval countdown and Intervals colour stop at the first boundary after the app is suspended.
- Experiment (owner chose continued processing over HealthKit and push, 2026-11-01): `ContinuedProcessingRunner` (iOS 26 `BGContinuedProcessingTask`) keeps every mode running while the app is away. REST has no total, so its progress is elapsed ÷ (elapsed + 10 minutes); check whether the system treats that as stalled. Internal TestFlight only. Check on the iPhone: the system card's place and look beside ours, its cancel control, whether the run lasts a 20-minute workout locked and with music, cue timing, battery. The simulator does not run these tasks. App Review fit (Apple presents the API for exports) is unknown.

# Next
- Slice 2: running-session persistence and restore.
- Slice 3: remove `LM_SKIP_METADATA_EXTRACTION`; Pause/Resume `LiveActivityIntent` and the card button.

# Later
- Slice 4: Record as workout, background loop and cues, Health save, recovery, policy documents, device check.
- Read Emoji Rangers and GymTimerPro completely before slice 3; record what was learned in context.md.

# Blocked
- Slice 4 release: needs one physical-iPhone check.

# Done
- 2026-11-01: reviewed and replaced the earlier plan (see context.md).
- 2026-11-01: slice 1, display. `WorkoutActivityState` and `WorkoutActivityDisplay` (pure, fake-time tests), `TimerSession` reports phase, pause, completion and reset once each, `LiveActivityController`, `FitnessTimerWidgets` extension (Lock Screen, StandBy, Dynamic Island compact/minimal/expanded, `.small` for Smart Stack and CarPlay), out-of-date state, "Open FIT TMR to update" in 11 languages. Evidence in context.md.
