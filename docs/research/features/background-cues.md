# Background cues

Audible cues must still sound when the screen is locked or FIT TMR is in the background. The recommended way is local notifications with custom sounds, scheduled for every computed boundary when the app leaves the foreground and cancelled when it returns. No silent-audio keep-alive. Recommendation: **Do**. This changes the "foreground only, no background alerts" product constraint. Label it as a product decision.

## What

- A pure function computes every future cue time from `WorkoutConfiguration` and `restStartedAt`, in the same elapsed timeline that `TimerEngine` uses.
- When `TimerSession.setForeground(false)` runs while `status == .running`, the session asks a `CueScheduling` adapter to register one `UNNotificationRequest` per boundary. Each request has a `UNTimeIntervalNotificationTrigger` and a `UNNotificationSound(named:)` from the bundled WAV files.
- `setForeground(true)`, `pause()`, `reset()` and `.completed` cancel all pending requests with `removePendingNotificationRequests(withIdentifiers:)`.
- Requests use `interruptionLevel = .timeSensitive` so they break through Focus and the Notification Summary.

## Why

- Today `TimerRootView` calls `session.setForeground(phase == .active)` on every `scenePhase` change. `setForeground(false)` calls `cancelUpdates()`, which cancels the update task and calls `cues.stop()`. No code runs until the app returns, so every boundary in between is silent. The elapsed time is reconciled correctly on return; only the sound is lost.
- The system delivers local notifications while the app is suspended or terminated. The app does not need background execution.
- App Review Guideline 2.5.4 allows background services only for their intended purpose and lists "local notifications" explicitly. Rejections for the `audio` background mode are documented when the reviewer cannot hear real audio content; reviewers write that the app "uses background audio to keep the app alive". FIT TMR plays short cues, not audible content, so `audio` is not legitimate here.
- The `audio` mode is legitimate only for continuous audible content, for example a timer that narrates each interval. Revisit if FIT TMR adds coaching speech.

## Why not

- Notification sounds obey the ringer switch. In Silent mode the phone vibrates and plays nothing. Only AlarmKit breaks through Silent mode (see `alarmkit.md`).
- Delivery is not guaranteed to the second. A 3-2-1 countdown as three separate notifications can bunch up. Prefer one request per boundary with one combined sound file.
- Maximum 64 pending requests per app. A 60-round EMOM with one request per boundary and one for completion exceeds it. Keep the soonest 64 and reschedule on the next foreground return.
- Sound files must be under 30 s, Linear PCM, IMA4, µLaw or aLaw in `aiff`, `wav` or `caf`.
- Rest mode's work phase is open-ended. Nothing can be scheduled until the person taps Start Rest. After that, one boundary is known.
- The person must grant notification permission. The UI must say what happens when it is denied.
- `.timeSensitive` needs the Time Sensitive Notifications capability and the person can turn it off per app.

## How

### Changes to this repository

- `FitnessTimer/Timing/CueSchedule.swift` (new, pure, `Sendable`, shared with the watch target): `struct ScheduledCue: Equatable, Sendable { let offset: Duration; let cue: TimerCue }` and `enum CueSchedule { static func cues(for configuration: WorkoutConfiguration, restStartedAt: Duration?) -> [ScheduledCue]; static func upcoming(_ cues: [ScheduledCue], after elapsed: Duration, limit: Int) -> [ScheduledCue] }`.
- `FitnessTimer/Timing/TimerDependencies.swift`: `@MainActor protocol CueScheduling { func requestAuthorization() async -> Bool; func schedule(_ cues: [ScheduledCue], from now: Duration) async; func cancelAll() async }`. The watch injects a no-op; the watch stays foreground-only.
- `FitnessTimer/Services/LocalNotificationCueScheduler.swift` (new, iOS only): wraps `UNUserNotificationCenter.current()`. Groups cues by boundary. Builds `UNMutableNotificationContent` with `title`, `sound = UNNotificationSound(named: UNNotificationSoundName("boundary.wav"))`, `interruptionLevel = .timeSensitive`. Implements `UNUserNotificationCenterDelegate.userNotificationCenter(_:willPresent:)` and returns `[]` so a late request never plays over the in-app cue.
- `FitnessTimer/Resources/Sounds/boundary.wav` (new): `beep.wav` three times at 1 s spacing followed by `transition.wav`, under 5 s. `completion.wav` is reused for the end. Add the new case to `FitnessTimer/Domain/SoundAsset.swift` and `FitnessTimerTests/SoundAssetTests.swift`.
- `FitnessTimer/Timing/TimerSession.swift`: in `setForeground(false)` with `status == .running`, compute `CueSchedule.upcoming(...)` from `elapsed` and call `schedule`. In `setForeground(true)`, `pause`, `reset` and on `.completed`, call `cancelAll`. Skip scheduling when `isSoundEnabled == false`.
- `FitnessTimer/Features/WorkoutSetupView.swift`: a short line that explains background sound and Silent mode, shown before the first Start.
- `FitnessTimer.xcodeproj/project.pbxproj`, target `FitnessTimer`: `CODE_SIGN_ENTITLEMENTS = Configuration/FitnessTimer.entitlements` (new) with `com.apple.developer.usernotifications.time-sensitive: true`. Confirm the key name in the Xcode capability editor; the documentation page did not load.
- `FitnessTimerTests/CueScheduleTests.swift` (new) and new cases in `FitnessTimerTests/TimerSessionTests.swift`.

Boundary schedule sketch for `CueSchedule`. All offsets are in the session's elapsed timeline. Preparation ends at 3 s.

```swift
static func boundaries(for c: WorkoutConfiguration, restStartedAt: Duration?) -> [(Duration, TimerCue)] {
    let lead = Duration.seconds(3)
    switch c.mode {
    case .amrap:
        return [(lead + .seconds(c.workSeconds), .completion)]
    case .emom:
        let ends = (1 ... c.rounds).map { lead + .seconds($0 * c.workSeconds) }
        return ends.dropLast().map { ($0, .transition) } + [(ends.last!, .completion)]
    case .intervals:
        let cycle = c.workSeconds + c.restSeconds
        var out: [(Duration, TimerCue)] = []
        for r in 0 ..< c.rounds {
            let workEnd = lead + .seconds(r * cycle + c.workSeconds)
            out.append((workEnd, r == c.rounds - 1 ? .completion : .transition))
            if r < c.rounds - 1 { out.append((lead + .seconds((r + 1) * cycle), .transition)) }
        }
        return out
    case .rest:
        guard let restStartedAt else { return [] }
        return [(restStartedAt + .seconds(c.restSeconds), .transition)]
    }
}
```

`cues(for:restStartedAt:)` expands each boundary into `.countdown(3)`, `.countdown(2)`, `.countdown(1)` at minus 3, 2 and 1 s plus the boundary cue, and adds the preparation `.transition` at 3 s. `upcoming(_:after:limit:)` keeps `offset > elapsed`, sorts and truncates to `limit` (64 minus other pending requests). The notification adapter merges each boundary's four cues into one request at `boundary - 3 s` with `boundary.wav`, and one request at the end with `completion.wav`.

### Steps

1. RED: `CueScheduleTests`. For Intervals 30/30 x 5, assert boundaries at 33, 63, 93, ... and `.completion` at 273 s. For EMOM 60 x 10, assert 9 transitions and completion at 603 s. For Rest with `restStartedAt = 40 s` and 90 s rest, assert one transition at 130 s. For AMRAP 600 s, assert only completion at 603 s.
2. GREEN: implement `CueSchedule.boundaries` and `cues`.
3. RED: property-style test. Step `TimerEngine.snapshot(at:)` from 0 to total + 1 s and collect `cue(from:to:)`. Assert equality with `CueSchedule.cues`.
4. GREEN/REFACTOR: fix any off-by-one; keep both functions pure.
5. RED: `TimerSessionTests`. With a `FakeCueScheduler`, `start(EMOM)` then advance 10 s then `setForeground(false)`. Assert `schedule` received cues with `offset > 10 s` only. `setForeground(true)` must call `cancelAll`. `pause()` while background must call `cancelAll`. `isSoundEnabled = false` must schedule nothing.
6. GREEN: wire `TimerSession`.
7. Implement `LocalNotificationCueScheduler`; add `boundary.wav`; verify the format with `afinfo`.
8. Add the entitlement and `.timeSensitive`.

### Verification

- `Scripts/verify.sh` green on iOS and watchOS.
- iPhone simulator: start Intervals, press Cmd+L. Hear `boundary.wav` 3 s before each boundary and `completion.wav` at the end. Unlock and return before a boundary; the in-app cue plays once and no notification sounds. Pause from the app and lock; nothing fires.
- Simulator cannot test the ringer switch, Focus breakthrough or delivery accuracy under low power. Test these on a device and report them.
- Check that pending requests never exceed 64 for a 100-round EMOM.

## Research

### Platform availability

- `UNUserNotificationCenter`, `UNTimeIntervalNotificationTrigger`, `UNNotificationSound(named:)`: iOS 10+. `UNNotificationInterruptionLevel.timeSensitive`: iOS 15+. Also on watchOS, but out of scope for the foreground-only watch app.
- Compared with `live-activities.md`: a Live Activity shows time but plays no sound. Compared with `alarmkit.md`: AlarmKit breaks through Silent mode but shows a full-screen alert per boundary. Local notifications are the quiet middle: audible when the ringer is on, no app execution, works for every boundary.

### Entitlements, capabilities and Info.plist keys

- Time Sensitive Notifications capability (entitlement `com.apple.developer.usernotifications.time-sensitive`; confirm in Xcode). No Apple approval, unlike Critical Alerts.
- No `UIBackgroundModes`. No Info.plist key for local notifications.
- Sound files in the main bundle; `FitnessTimer/Resources/Sounds` already ships there.

### App Review and policy notes

- Guideline 2.5.4: "Multitasking apps may only use background services for their intended purposes: VoIP, audio playback, location, task completion, local notifications, etc."
- Guideline 2.5.16: notifications must relate to the app's content.
- Time Sensitive is for notifications that need immediate attention. A phase change in a running workout qualifies. The person can disable it per app.
- Documented 2.5.4 rejections: apps with the `audio` mode were rejected until reviewers could hear real content.

### Comparable implementations

- Periodic Timer (Vladimir Kelin): repeats via local notifications, needs notification permission to work in the background, tells users to set Banner Style to Persistent. https://apps.apple.com/us/app/id933241656
- Interval Timer for Tasks: uses local notifications for background alerts; reviewers note sounds stop when Lock Screen notifications are off. https://apps.apple.com/us/app/interval-timer-for-tasks/id1455772101
- GymTimerPro (open source, Swift): Live Activity first, local-notification fallback for rest end. https://github.com/AlejandroEsteveMaza/GymTimerPro
- AppleVis thread on interval timers: notification-based timers, the 30 s sound limit and the 64-request limit. https://applevis.com/comment/40133

### Open questions

- One request per boundary (3-2-1 plus tone in one file) or four requests? Device tests decide.
- Keep the Live Activity and notifications in one release, or ship notifications first?

### Sources

- [App Review Guidelines, 2.5.4 and 2.5.16](https://developer.apple.com/app-store/review/guidelines/) (Apple)
- [Scheduling a notification locally from your app](https://developer.apple.com/documentation/usernotifications/scheduling-a-notification-locally-from-your-app) (Apple)
- [UNNotificationSound](https://developer.apple.com/documentation/usernotifications/unnotificationsound) (Apple)
- [UNNotificationInterruptionLevel.timeSensitive](https://developer.apple.com/documentation/usernotifications/unnotificationinterruptionlevel/timesensitive) (Apple)
- [Configuring background execution modes](https://developer.apple.com/documentation/xcode/configuring-background-execution-modes) (Apple)
- [Does UNNotificationRequest have a 64-notification limit?](https://developer.apple.com/forums/thread/811171) (Apple Developer Forums, Apple engineer answer)
- [Repeatedly rejected for Guideline 2.5.4](https://developer.apple.com/forums/thread/826849) (Apple Developer Forums)
- [WWDC21 10091 Send communication and Time Sensitive notifications, notes](https://wwdcnotes.com/documentation/wwdc21-10091-send-communication-and-time-sensitive-notifications/)
