# Simulator console lines

This page lists the console lines that FIT TMR shows when you run it from Xcode on the iOS 27.2 and watchOS 27.2 simulators. Each line has a classification, the evidence, and the action. Read this page before you investigate a console line again.

Investigated 2026-10-31 with Xcode 27.2 RC (27B48), iOS 27.2 (24B114) simulator on an iPhone Air, and watchOS 27.2 (24S116) on an Apple Watch SE 3 (40mm).

## Classifications

- **App, fixed**: FIT TMR caused the line without need. The fix is in the code.
- **App, required**: FIT TMR causes the line by a necessary call, such as playing a sound. The simulator has no tuning data for the audio hardware, so it logs the line. No action.
- **OS noise**: the line also appears for a blank SwiftUI app on the same runtime, or comes from system code that FIT TMR does not call. No action.

## Lines

| Line | When | Classification | Evidence | Action |
| --- | --- | --- | --- | --- |
| `AddInstanceForFactory: No factory registered for id <CFUUID …> F8BB1C28-BAE8-11D6-9C31-00039315CD46` | Before the fix: at launch on iOS and watchOS. After the fix: at the first sound only. | App, fixed (launch); app, required (first sound) | An LLDB breakpoint on `CFPlugInAddInstanceForFactory` stopped in `HALSystem::InitializeDevices()`, called from `-[AVAudioSession deactivateWithOptions:completionHandler:]`. `TimerSession.setForeground` runs at launch and calls `AudioCuePlayer.stop()`, which deactivated a session that the app had never activated. A blank app logs the line when it plays its first sound, and does not log it at launch. | Fixed: `AudioCuePlayer.stop()` releases the session only after `play()` queued a sound. Tests: `AudioCuePlayerTests`. |
| `Failed to prepare AudioConverterService: -304` (`AudioConverterOOP.cpp`) | At launch on iOS | App, required | A blank app logs it when it calls `CHHapticEngine.capabilitiesForHardware()`. FIT TMR does not log it when launched with `-assumeHapticHardware`, which skips that call. The call is the documented way to find haptic hardware. | No action. |
| `Invalidation handler: Connection cannot be formed.` (`carc`) | First sound | App, required | A blank app logs it at its first `AVAudioPlayer.play()`. | No action. |
| `EnhanceDialogueProcessor has no tuning for unrecognized device type` and `EnhanceDialogueProcessor() - Product does not have valid tuning at ''` | First sound, iOS only | App, required | A blank app logs both lines twice at its first sound. The simulator has no device tuning file. | No action. |
| `LoudnessManager.mm … ReadPListFile: unable to open stream for LoudnessManager plist`, `GetHardwarePlatformKey: cannot get acoustic ID` | First sound | App, required | A blank app logs them at its first sound. | No action. |
| `LoudnessManager.mm … IsHardwareSupported: no plist loaded, disallowing hardware` | Two lines for each sound | App, required | A blank app logs two lines for each sound. The count grows with the number of 3-2-1 and phase cues, so a longer workout shows more lines (18 lines is 9 sounds). | No action. Each cue is one sound. |
| `IOSurfaceClientSetSurfaceNotify failed e00002c7` | Once, while the running screen draws | OS noise | An LLDB breakpoint stopped in `RB::SurfacePool::SurfacePool()` (SwiftUI's RenderBox renderer) from a Core Animation commit. FIT TMR does not call IOSurface. `e00002c7` is `kIOReturnUnsupported`. | No action. |
| `cannot add handler to 0 from 0 - dropping` (`com.apple.coreanimation`) | Launch and when sheets or controls change | OS noise | A blank app with three SwiftUI `Button`s logs it at launch. The watch app logs it too. | No action. |
| `non-launching port is incompatible with service identifier "com.apple.PointerUI.pointeruid.default-service"` | Launch | OS noise | A blank app with SwiftUI `Button`s logs it. A blank app with only `Text` does not. | No action. |
| `Failed to send CA Event for app launch measurements …` (`FirstFramePresentationMetric`, `ExtendedLaunchMetrics`) | Launch, some runs only | OS noise | A blank app with only `Text` logs both lines on some runs. | No action. |
| `objc[…]: Class UIAccessibilityLoaderWebShared is implemented in both …/WebKit.axbundle/WebKit and …/WebCore.axbundle/WebCore` | When accessibility starts in the app | OS noise | A blank app logs it when app accessibility is on (`ApplicationAccessibilityEnabled`) or when an XCUITest attaches. Both paths are inside the simulator runtime. | No action. |
| `AX Safe category class 'SLHighlightDisambiguationPillViewAccessibility' was not found!` | Next to the accessibility loader line | OS noise (not reproduced) | Not reproduced. The class belongs to a system accessibility bundle. FIT TMR has no accessibility bundles or categories. | No action. |
| `void * _Nullable NSMapGet(NSMapTable * _Nonnull, const void * _Nullable): map table argument is NULL` | Next to the accessibility loader line | OS noise (not reproduced) | Not reproduced. FIT TMR does not call `NSMapGet` or use `NSMapTable`. | No action. |
| `Debug session ended with code 9: killed` | When you stop the app | Not a fault | Code 9 is SIGKILL. Xcode prints the line when you stop the app. Not checked in the Xcode window during this investigation. | No action. |

Pause, resume, mute, unmute, reset, the Presets sheet, the duration editor and keyboard, background, and foreground did not add new lines from this list.

## Apple guidance

Apple Developer Technical Support says to fix log messages that point to a real problem. If a message is not obviously caused by your code, it can be log noise. Two questions help: does the message come with a specific failure, and does it name APIs or data that you use? If both answers are no, you can ignore it. See [On Log Noise](https://developer.apple.com/forums/thread/115461).

## Rules

- Do not hide console lines with `OS_ACTIVITY_MODE` or other environment variables in the shared schemes. Do not suppress them in code. That also hides real problems.
- Keep audio-session activation and deactivation off the main actor. Keep the `AudioCuePlayer` queue order.

## How to reproduce

1. Make a simulator for the runtime that you want to check, so that you do not change a simulator that someone else uses:
   `xcrun simctl create "Console iPhone" com.apple.CoreSimulator.SimDeviceType.iPhone-Air com.apple.CoreSimulator.SimRuntime.iOS-27-2`
2. Build and install the Debug app. Then show the same `os_log` lines that Xcode shows:
   `SIMCTL_CHILD_OS_ACTIVITY_DT_MODE=YES xcrun simctl launch --console-pty <simulator id> dev.aquilon.fitnesstimer`
   This variable applies only to that launch. Do not add it to a scheme.
3. To find the code that causes a line, attach LLDB with `xcrun simctl launch --wait-for-debugger …` and set a breakpoint on the function that logs it. Do not use conditional breakpoints on functions that run often, such as `NSMapGet`. They make the app too slow and can stop the simulator.
4. Compare with a blank SwiftUI app on the same simulator. A line that the blank app also logs is OS noise.

## Physical device

These lines are for the simulator. A physical iPhone or Apple Watch has tuning data and haptic hardware, so most audio lines do not appear there. The fix makes no audio-session calls at launch on a device either. Check audio cues and the console on a physical device before release.
