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
