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
- [ ] Hint overflow with doubled strings on 393×852 phones (see `context.md` > Known issue). Fix and focused test exist
      in the other agent's uncommitted local-distribution work; commit, then rerun `LongTextLayoutTests`,
      `PoseLayoutTests` and `AirPlayControlTests` on iPhone 16 and iPhone 17 Pro Max.
- [ ] TestFlight "What to Test" note for TV mode (drafted in `TestFlight/WhatToTest.en-US.txt`, not committed).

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
- [ ] Native-speaker review of the three new strings ("Show on TV", its hint, and the Screen Mirroring hint).
- [ ] Regenerate the store screenshots: the setup frames do not show the AirPlay button and hint yet.
- [ ] Mention TV mode in the App Store listing once the device check passes.
