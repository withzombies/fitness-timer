# External display

This feature shows a large clock on a gym TV through AirPlay or a wired display. The iPhone keeps the controls; the TV shows the digits, the phase colour and the round. iOS gives apps a dedicated non-interactive scene for this. The work is one new SwiftUI view that reads the same `TimerSession`, plus a scene accessory. Recommendation: **Done for iOS 27+; Apple TV check open**.

Status (2026-10-31): built for iOS 27+ and merged into `main` (`8559c2e`).
- `ExternalTimerView` shows ready, lead-in, running, paused and completed stages full screen, with no controls and a
  5% overscan margin; the phone stays the remote.
- `TimerRootView` registers it with `sceneAccessory { ExternalNonInteractiveAccessory { … } }`;
  `UIApplicationSupportsMultipleScenes` is now YES, and the app-level scene phase alone drives the session.
- Start it from Control Center > Screen Mirroring or with a cable. An `AVRoutePickerView` button and a Screen
  Mirroring hint were built, then removed: on a device the button moved only the sound, and the hint crowded START.
- iOS 26 keeps the old behaviour (plain mirroring); the iOS 26 UIKit path below was not built.
- Open: the Apple TV checks, and a hint-overflow fix for doubled strings on 393×852 phones. See
  `plans/active/external-display/`.

Correction to the notes below: iOS 27 has a SwiftUI-only path (`View.sceneAccessory` with
`ExternalNonInteractiveAccessory`), so no `UIViewControllerRepresentable` host or scene delegate is needed, but
`UIApplicationSupportsMultipleScenes` must be YES; without it iOS keeps the app to one scene and mirrors it. The
simulator cannot test it: Xcode 27 Device Hub has no external-display option.

## What

- A second window on the connected display with the role `UIWindowSceneSessionRoleExternalDisplayNonInteractive` (`UISceneSession.Role.windowExternalDisplayNonInteractive`).
- The window hosts a SwiftUI `ExternalDisplayView` in a `UIHostingController`. The view observes the single `TimerSession` (`@MainActor @Observable`).
- An AirPlay button made from `AVRoutePickerView`.
- Without this feature, the TV only mirrors the phone screen, including the controls.

## Why

- CrossFit boxes and group classes run one timer for the room. A dedicated window gives full-screen digits without the phone UI.
- The comparable "Seconds" app lists external display and AirPlay mirroring as a selling point. "Power Interval Timer" and "PushPress Timer" use Apple TV.
- The app already derives time from one clock and one session. A second view adds no new timing logic.
- The simulator can test wired displays through its I/O > External Displays menu.

## Why not

- iOS 27 changed the API. The app receives the external scene only after it registers a `UISceneAccessory` (iOS 27+). The old Info.plist role path still works on iOS 26. The app must support both because the minimum is iOS 26.
- `UIApplicationSupportsMultipleScenes` must become `true`. On iPad this also enables multiple app windows, which the layout tests do not cover today.
- There is no SwiftUI-only path on iOS 26 or iOS 27. SwiftUI `WindowGroup` cannot target the external role. The accessory API needs a `UIViewController`.
- When the phone locks, the app goes to the background, `TimerSession.setForeground(false)` stops the update loop, and the external content stops. AirPlay screen mirroring also stops when the phone locks. Users must keep the phone awake; the app already disables the idle timer while running.
- AirPlay cannot be tested in the simulator. The scene accessory and Stage Manager need devices.
- On an M-series iPad with Stage Manager extended display, the system gives an interactive `windowApplication` scene instead. The non-interactive scene appears only in mirroring mode.

## How

### Changes to this repository

- `FitnessTimer.xcodeproj/project.pbxproj`, `FitnessTimer` the checked-in app Info.plist: set `UIApplicationSupportsMultipleScenes: true`. Replace the empty `UISceneConfigurations` with `UIWindowSceneSessionRoleExternalDisplayNonInteractive: [{ UISceneConfigurationName: "External Display", UISceneDelegateClassName: "$(PRODUCT_MODULE_NAME).ExternalDisplaySceneDelegate" }]`. Keep the main window as a SwiftUI `WindowGroup`.
- `FitnessTimer/App/FitnessTimerApp.swift`: add `@UIApplicationDelegateAdaptor(AppDelegate.self)`. Register the session with `ExternalDisplayCoordinator.shared` at init.
- `FitnessTimer/App/AppDelegate.swift` (new): `application(_:configurationForConnecting:options:)`. For `.windowExternalDisplayNonInteractive` return a `UISceneConfiguration` with `delegateClass = ExternalDisplaySceneDelegate.self`. For other roles return `UISceneConfiguration(name: nil, sessionRole: role)` with no delegate so SwiftUI keeps the main window. This is the iOS 26 path.
- `FitnessTimer/App/ExternalDisplaySceneDelegate.swift` (new): `UIResponder, UIWindowSceneDelegate`. In `scene(_:willConnectTo:options:)` create `UIWindow(windowScene:)`, set `rootViewController = UIHostingController(rootView: ExternalDisplayView(session:))`, and call `makeKeyAndVisible()`. Clear the window in `sceneDidDisconnect(_:)`.
- `FitnessTimer/App/ExternalDisplayCoordinator.swift` (new): `@MainActor final class` that holds the `TimerSession` for the scene delegate. One instance; no `nonisolated(unsafe)`. On iOS 27 pass the session through `UISceneAccessory.externalNonInteractive(sceneConfiguration:userInfo:)` and read `connectionOptions.sceneAccessoryUserInfo`.
- `FitnessTimer/Features/ExternalDisplayAccessoryHost.swift` (new): `UIViewControllerRepresentable` whose controller calls `registerSceneAccessory(_:)` in `viewDidLoad` under `if #available(iOS 27, *)` and keeps the `UISceneAccessoryRegistration`. Place it once in `TimerRootView`. The registration belongs to the top-most presented controller, so keep it at the root.
- `FitnessTimer/Features/ExternalDisplayView.swift` (new): reuses `TimerDisplay`, `TimerTheme` and `TimerReadout`. No controls. Padding of at least 5 percent on each side for TV overscan. Respects `safeAreaInsets`.
- `FitnessTimer/Features/RoutePickerButton.swift` (new): `UIViewRepresentable` around `AVRoutePickerView` with `prioritizesVideoDevices = true`. Show it in `WorkoutSetupView.swift` and `RunningWorkoutView.swift` on iPhone and iPad only.
- `FitnessTimer/Features/TimerPreviews.swift`: add a preview for `ExternalDisplayView` at 1920 x 1080 points.

### Steps

1. RED: add `FitnessTimerTests/ExternalDisplayPresentationTests.swift` (new). Build a `TimerSession` with the fake clock, start an Intervals configuration, advance to the rest phase, and assert a pure `ExternalDisplayPresentation(snapshot:status:)` value gives the rest colour token, the readout text and the round label. GREEN: add the presentation type next to the existing presentation code. REFACTOR: share helpers with `WorkoutPresentationTests.swift`.
2. RED: assert `ExternalDisplayCoordinator` returns the registered session and returns `nil` before registration. GREEN: implement.
3. Add `ExternalDisplayView` and the preview. Verify it in the canvas.
4. Add `AppDelegate`, the scene delegate and the FitnessTimer.xcodeproj/project.pbxproj manifest. Run the iOS UI tests to confirm the main window still appears with multiple scenes enabled.
5. Add the iOS 27 accessory host. Keep the iOS 26 delegate path; Apple says the older code can stay.
6. Add `RoutePickerButton`. Add a UI test in `FitnessTimerUITests/LayoutTests.swift` that the button is present on iPhone and iPad and absent on watch.
7. Commit after each green step with zero warnings.

### Verification

- `Scripts/verify.sh`.
- iOS 26 simulator: I/O > External Displays > 1920 x 1080. Start a workout; the external window shows the digits and updates. Rotate the phone; the external window must not change. Reset; the external window shows the ready state.
- iOS 27 simulator: the same, through the accessory registration.
- Device with a USB-C to HDMI adapter: check overscan margins on a real TV. Lock the phone and record what the TV shows.
- Device with Apple TV: Control Center > Screen Mirroring, then confirm the dedicated window replaces the mirror. Test if `AVRoutePickerView` can start mirroring; Unknown; check on a device. If not, add a hint to use Control Center.
- iPad with Stage Manager: confirm the behaviour with extended display on and off.
- AirPlay, lock behaviour and Stage Manager cannot be verified in the simulator.

## Research

### Platform availability

- `UISceneSession.Role.windowExternalDisplayNonInteractive`: iOS 16+. Content spans the full external screen. The scene accepts no input.
- `UISceneAccessory`, `UISceneAccessoryRegistration`, `UIViewController.registerSceneAccessory(_:)`, `unregisterSceneAccessory(_:)`: iOS 27+. From iOS 27 the system delivers the external scene only after registration. `isEnabled` pauses the content; `isAvailable` reports if a display is present.
- `UIScreen.didConnectNotification` and `didDisconnectNotification` are deprecated; use scenes.
- `UIScreen.overscanCompensation` (`.scale`, `.insetBounds`, `.none`) and `overscanCompensationInsets`: iOS 5+. Read the screen from `windowScene.screen`.
- `UIScreen.availableModes` and `UIScreenMode` allow a different mode only for the non-interactive role.
- `AVRoutePickerView`: iOS 11+. `prioritizesVideoDevices` lists Apple TV first. No SwiftUI type exists; wrap it.

### Entitlements, capabilities and Info.plist keys

- `UIApplicationSceneManifest` > `UIApplicationSupportsMultipleScenes: true`.
- `UIApplicationSceneManifest` > `UISceneConfigurations` > `UIWindowSceneSessionRoleExternalDisplayNonInteractive` with `UISceneConfigurationName` and `UISceneDelegateClassName`.
- No entitlement. No usage description. No App Group.

### App Review and policy notes

- No special guideline applies. The app must stay fully usable without the external display (Apple's guidance).
- Guideline 2.5.1: use the scene API for its purpose. Do not hide controls on the TV window that the user needs.

### Comparable implementations

- Seconds Interval Timer: "external display and AirPlay mirroring" with a privacy mode that hides client timers while navigating. https://apps.apple.com/app/id475816966
- Power Interval Timer: native tvOS app plus AirPlay casting, with TV layouts for gyms. https://mwm.ai/apps/power-interval-timer/6758246007
- PushPress Timer: free interval timer that needs a paired Apple TV to show on a TV. https://www.pushpress.com/workout-timer/interval-timer

### Open questions

- Does choosing an Apple TV in `AVRoutePickerView` start screen mirroring for an app without `AVPlayer` content? No: on a device (2026-10-31) it moved only the audio. Screen Mirroring sent the picture. The button was removed.
- Does iOS 27's accessory path also require `UIApplicationSupportsMultipleScenes: true`? Unknown; check with the iOS 27 simulator.
- Should the TV show the 3-second preparation count and the AMRAP round count? Likely yes.
- Should multiple iPad windows be allowed, or should the app limit them? SwiftUI offers no direct switch once multiple scenes are on.

### Sources

- [Presenting content on a connected display](https://developer.apple.com/documentation/uikit/presenting-content-on-a-connected-display)
- [UISceneAccessory](https://developer.apple.com/documentation/uikit/uisceneaccessory)
- [UISceneSession.Role.windowExternalDisplayNonInteractive](https://developer.apple.com/documentation/uikit/uiscenesession/role-swift.struct/windowexternaldisplaynoninteractive)
- [UIWindowSceneSessionRoleExternalDisplay manifest key](https://developer.apple.com/documentation/bundleresources/information-property-list/uiapplicationscenemanifest/uisceneconfigurations/uiwindowscenesessionroleexternaldisplay)
- [UIScreen.overscanCompensation](https://developer.apple.com/documentation/uikit/uiscreen/overscancompensation-swift.property)
- [AVRoutePickerView](https://developer.apple.com/documentation/avkit/avroutepickerview)
- [Forum: External Display stops working at iOS 27 / Xcode 27](https://developer.apple.com/forums/thread/850825)
- [Forum: External Display Support in iOS App (Stage Manager answer)](https://developer.apple.com/forums/thread/738575)
- [Forum: External Window when Mirroring (SwiftUI)](https://developer.apple.com/forums/thread/719762)
- [Cindori: SwiftUI external display on iOS](https://cindori.com/developer/swiftui-external-display-ios)
- [Infuse community: external display freezes when the screen is off](https://community.firecore.com/t/external-display-freezes-when-screen-off/38734)
