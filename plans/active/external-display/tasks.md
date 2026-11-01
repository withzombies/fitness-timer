# Tasks

## Done
- [x] Shared `WorkoutStage`, `PhaseTint` and `RoundSubtitle` in Domain.
- [x] App-level scene phase drives the session.
- [x] `ExternalTimerView` with 1920×1080 previews.
- [x] iOS 27 scene accessory and multiple-scene support.
- [x] AirPlay picker beside the cue buttons, Screen Mirroring hint, strings in all 11 languages.
- [x] Docs: README TV-mode section, feature index, research-doc status and correction.
- [x] Merged into `main` (`8559c2e`) and pushed; Xcode Cloud and TestFlight started.

## In progress
- [x] Remove the AirPlay picker and the Screen Mirroring hint (device: the picker moved only the sound; the hint
      crowded START). This also closes the hint-overflow issue.
- [x] Show each phase name once: no repeated REST or PAUSED line on the phone or the TV.
- [x] Scale the TV phase label and countdown prompt with the screen; larger TV caption and round line.
- [x] Larger setup subtitle on the phone.
- [x] Setup toolbar above the mode picker; full-width START; setup fills the iPhone 13 mini height.
- [x] Regenerate the store screenshots for the new setup layout.
- [ ] TestFlight "What to Test" note for TV mode (drafted in `TestFlight/WhatToTest.en-US.txt`, not committed).

## Needs an Apple TV (owner)
- [ ] Delete and reinstall the app, then Control Center > Screen Mirroring: the TV shows the timer view, not a mirror.
- [ ] Run each mode through lead-in, work, rest, pause, reset and completion; the TV follows the phone.
- [ ] Beeps play on the TV and are not clipped at 3, 2, 1. If they clip, keep the audio session active between cues
      (`AudioCuePlayer`) with a RED test first.
- [x] What the AirPlay picker does by itself: audio only (owner, 2026-10-31). Removed.
- [ ] Overscan: text stays inside the TV's visible area.
- [ ] Lock the phone and record what the TV shows.
- [ ] iPad: a second window shares the running timer; Stage Manager extended display gives an interactive window.

## Follow-ups
- [ ] Mention TV mode in the App Store listing once the device check passes.
