# Context

## Study (2026-10-31)
- Apple, "Presenting content on a connected display": from iOS 27 an app receives the
  `windowExternalDisplayNonInteractive` scene only after it registers a scene accessory; the accessory's content
  replaces the system mirror. https://developer.apple.com/documentation/uikit/presenting-content-on-a-connected-display
- Apple, `View.sceneAccessory(content:)` and `ExternalNonInteractiveAccessory` (iOS 27): attach to the root view;
  `onAvailabilityChange` reports a display; `onAppear`/`onDisappear` mark presentation. Confirmed in the Xcode 27.2
  `SwiftUI.swiftinterface`. https://developer.apple.com/documentation/swiftui/view/sceneaccessory(content:)
- Community iOS 27 implementations: tangzzz-fan/ExternalDisplayDemo, Sppqq/sweet-lyrics-ios PR #83 and
  jamaikak/moonlight-ios PR #4 all set `UIApplicationSupportsMultipleScenes` to YES; without it iOS keeps the app to
  one scene and mirrors it, with no error. The demo notes that changing scene settings can need a reinstall, or a
  stale session shows a black screen.
- Apple Developer Forums 847318 and 835708: Xcode 27 Device Hub has no external-display option for simulators. The
  `simctl io screenConfig` ports power on but iOS does not treat them as a connected display (black screenshot).
- Comparable apps: Seconds Interval Timer, Power Interval Timer and PushPress Timer (see
  `docs/research/features/external-display.md`).

## Decisions
- iOS 27+ only (user choice); the deployment target stays iOS 26 and the feature is `#available`-gated.
- The app-level scene phase owns `TimerSession.setForeground`; the TV scene never changes it.
- The TV view skips the phone's scrolling round list: its text is too small to read across a room.
- Ready shows the FIT TMR wordmark, not the phone's unsaved setup draft, which lives in phone view state.
- `AudioCuePlayer` is unchanged until a device shows clipped beeps on AirPlay.

## Evidence
- Unit: `WorkoutStageTests` (stage, tint, round line) with the fake clock.
- UI: `ForegroundTests` (clock resumes after the Home Screen), `AirPlayControlTests`, and the picker and hint added to
  `LanguageLayoutTests` and `LongTextLayoutTests`; launch, layout and persistence tests pass on iPhone 17 Pro Max and
  iPad Pro 13-inch with multiple scenes enabled.
- The TV view was rendered at 1920×1080 for every stage with `ImageRenderer` and reviewed.
- Merged into `main` as `8559c2e` on 2026-10-31 (six commits from `6b35067`), rebased on `2db95c4`; unit and Python
  checks passed again after the rebase. The push started Xcode Cloud and a TestFlight build.

## Known issue (found 2026-10-31, fix in progress)
The local full verification for TestFlight build 48 (from `54a32c9`) failed `LongTextLayoutTests`: with doubled
strings on a 393×852 iPhone (iPhone 16 size), `airplay.hint` sat at y 819.67 + 47, below the window. The AirPlay
runs above used the taller iPhone 17 Pro Max, so they missed it. The other agent's local-distribution work reproduces
it with `AirPlayControlTests.testDoubledIntervalSetupKeepsMirroringHintOnScreen` and fixes it by letting the two
24-point setup spacers yield and grouping the hint with the START row at 8-point spacing; `PoseLayoutTests` and both
AirPlay tests pass on iPhone 16 with that change (`TestFlightHintAndPoseGreen.xcresult`). It is not committed yet;
see `plans/archive/local-distribution/`. The build-48 snapshot that failed must not be uploaded.

## Testing limits
- Xcode 27 Device Hub cannot attach an external display to a simulator, and `simctl io screenConfig` ports stay
  black, so the TV window itself is verified only on a device.

## Owner feedback on build 50 (2026-10-31)
- The in-app AirPlay picker sent only the audio to the Apple TV; Control Center > Screen Mirroring sent the picture.
  Screen Mirroring may also have sent the sound; this is not confirmed (see the open Apple TV beep task).
  The picker and the Screen Mirroring hint were removed: the hint crowded START, and the owner did not want it.
- Rest mode showed REST three times: the caption (mode name), `RoundSubtitle` (phase) and the `TimerDisplay` phase
  label. Paused Intervals showed PAUSED twice for the same reason.
- On the TV the phase label (44 pt) and countdown prompt (18 pt) did not scale with the screen.
- Fixes verified locally on 2026-10-31: `WorkoutStageTests`, `TimerDisplayMetricsTests` and all unit tests;
  `LongTextLayoutTests`, `PoseLayoutTests` and `LanguageLayoutTests` on iPhone 17e; `LayoutTests`, `ForegroundTests`
  and `LaunchTests` on iPhone 17 (`testCompletedWorkoutFitsEveryRotation` timed out once in a rotation wait and passed
  alone). TV stages rendered at 1920×1080 with `ImageRenderer` and reviewed. Full `Scripts/verify.sh` runs in Xcode
  Cloud; the TV sizes still need a check on a real TV.

## Setup toolbar and full-width START (2026-10-31)
- Study: Apple HIG Toolbars ("Prioritize only the most important items… Create a More menu"; "Only specify one
  primary action"), Pull-down buttons ("Avoid putting all of a view's actions in one pull-down button"; a menu needs
  about three items), Menus, and Buttons (full-width primary buttons, stated in the watchOS section). Hamburger menus
  are not an HIG component; third-party summaries call them an iOS anti-pattern. Comparable timer apps' setup
  layouts could not be confirmed from their App Store text.
- Decision (owner chose option A): presets lead and the haptics and sound toggles trail in a row above the mode
  picker, matching the running header; START takes the full width. No More menu: sound and haptics stay one tap.
- The iPhone 13 mini (375×812) did not fill its height: below 700 points the setup dropped its spacers. The spacers
  now always stay. Compact sizes still start below 700 points: full-size Intervals fields push START off the mini.
  Wide, short windows (phone landscape) put the toolbar beside the mode picker, because a separate row pushed START
  off a 375-point-tall window.
- Accessibility sizes: icons in fixed 56-point buttons grew past their buttons at AX5; they now stop at xxxLarge
  with the Large Content Viewer, like system bar icons. Workout button labels shrink to one line ("Отменить"
  wrapped on the 375-point lead-in screen).
- Store screenshots regenerated; only `01-modes` and `05-rest` changed meaningfully. Other frames differed only
  by rendering noise or the unfixed watch clock time and were left as they were.
