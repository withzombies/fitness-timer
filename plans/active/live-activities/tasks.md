# Now
- Slice 1 review: check the presentations on a physical iPhone (StandBy, Always-On, Watch Smart Stack) when one is available.
- Merge condition (owner, 2026-11-01): background runtime must ship before `live-activities-display` merges to `main`. Until then the island's interval countdown and Intervals colour stop at the first boundary after the app is suspended.
- Background runtime (owner decision, 2026-11-02): HealthKit workout session with no builder, plus the held audio session for cues (`WorkoutKeepAlive`). The audio keep-alive alone (2026-11-01) kept the process alive, but iOS refused card updates ("only playing background media"). Check on the connected iPhone without a debugger: the Health prompt, card updates at every phase while locked ("permitted to update activity"), cues while locked, nothing written to Health or Fitness, what the phone or a paired watch shows during the session, a call mid-workout, battery.
- Removed: continued processing (`ContinuedProcessingRunner`, its `Info.plist` key and the system-card status).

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
