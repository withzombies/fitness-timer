# Tasks

## Done
- [x] Shared `WorkoutStage`, `PhaseTint` and `RoundSubtitle` in Domain.
- [x] App-level scene phase drives the session.
- [x] `ExternalTimerView` with 1920×1080 previews.
- [x] iOS 27 scene accessory and multiple-scene support.
- [x] AirPlay picker beside the cue buttons, Screen Mirroring hint, strings in all 11 languages.

## Needs an Apple TV (owner)
- [ ] Delete and reinstall the app, then Control Center > Screen Mirroring: the TV shows the timer view, not a mirror.
- [ ] Run each mode through lead-in, work, rest, pause, reset and completion; the TV follows the phone.
- [ ] Beeps play on the TV and are not clipped at 3, 2, 1. If they clip, keep the audio session active between cues
      (`AudioCuePlayer`) with a RED test first.
- [ ] What the AirPlay picker does by itself (audio only, or the picture too). If it does nothing useful, remove it
      and keep the hint.
- [ ] Overscan: text stays inside the TV's visible area.
- [ ] Lock the phone and record what the TV shows.
- [ ] iPad: a second window shares the running timer; Stage Manager extended display gives an interactive window.

## Follow-ups
- [ ] Native-speaker review of the three new strings.
- [ ] Mention TV mode in the App Store listing once the device check passes.
