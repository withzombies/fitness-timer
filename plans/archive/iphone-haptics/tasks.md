# Tasks

## Now

## Next

## Later
- Spoken cues and VoiceOver announcements (see docs/research/features/haptics-spoken-cues.md).
- Physical iPhone check: haptic feel, silent switch, System Haptics off; iPad shows no haptics control.
- Regenerate App Store screenshots so the iPhone frames show the haptics button.

## Blocked

## Done
- Persist `isHapticsEnabled` with the sound setting (coordinator, at merge; unit test `hapticsSettingIsStoredAndRestored`).
- Merged into `main`; UI tests launch with the in-memory store.
- Domain mapping and independent sound/haptics gating in `TimerSession` (unit tests).
- iOS `HapticFeedbackPlayer` and watch `WatchHapticPlayer`; `WatchCuePlayer` deleted.
- iPhone and watch haptics controls with UI tests; layout tests include the control.
- README and research doc updated.
