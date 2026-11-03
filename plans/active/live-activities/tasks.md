# Now
- Device checks still open: Health access declined (cues still play, card falls back), a phone call mid-workout, a long workout with music, cues on Silent, battery, a paired Apple Watch, StandBy, CarPlay.
- Device checks moved from the archived rest-work-cycle plan: physical-device audio and auto-lock during a rest/work cycle, and dedicated Duo and accessibility layout checks.
- Check that Health and Fitness show no FIT TMR workout, and whether Journal or Siri suggest one (iOS logs a workout event in Biome).
- Checks moved from the archived code-review-cleanup plan (they need a device, a paired watch or the Xcode window):
  - VoiceOver speaks the time on a paused Lock Screen card.
  - A phone call mid-cue: the cue stops, and the next cues play after the call (AudioCuePlayer interruption handling).
  - The Health sheet shows at first launch on a real iPad (the iPad simulator shows it).
  - The Health sheet text and `NSHealthUpdateUsageDescription` say "your iPhone" on iPad too. Choose a device-neutral text and get a reviewed translation for every language.
  - Run `TestPlans/FitnessTimerWatchDevice.xctestplan` (Double Tap) on a paired Apple Watch.
  - Give the terminal Accessibility access, then run the Duo store pose (`Scripts/duo_pose.applescript`) and PoseLayoutTests on the Duo simulator.
  - Open the iPhone and watch preview canvases (`PreviewSupport.swift`) and check the Intervals lead-in colors.
  - Run one real `Scripts/distribute.py build`, which now checks the embedded widgets extension.
  - Deploy the updated `Marketing/AppStore/privacy-policy.md` (Apple Health section) to https://www.aquilon.dev/fittmr/privacy/.

# Next
- Pause/Resume button on the card (App Intents).
- App Review notes and screen recording for guidelines 2.5.1 and 2.5.4.

# Done
- 2026-11-02: Live Activity and Dynamic Island display, background runtime through an HealthKit workout session that saves nothing, held audio for cues, launch Health sheet, card removed on swipe-away. Device evidence in context.md.
