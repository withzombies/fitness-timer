# Phone and watch sync

This document covers two different features. The first is preset sync: copy saved workout configurations between the iPhone app and the watch app. The second is live session sync: show and control one running workout on both devices. The README and AGENTS.md state that there is no phone/watch sync and that docs must not imply it. Both features therefore need a product decision. Recommendation: preset sync is **Do later**, after a presets feature exists in the repository. Live session sync is **Do not do now**.

## What

- Preset sync: when the user saves a preset on one device, the other device shows the same preset. Transport options are WatchConnectivity, CloudKit through SwiftData, or `NSUbiquitousKeyValueStore`.
- Live session sync: the watch shows the phone's running EMOM, or the phone shows the watch's running AMRAP. Both devices can pause, resume and reset. Apple's sanctioned path is HealthKit workout mirroring.
- Related cheap win: Handoff between iPhone and iPad with `NSUserActivity`, which carries the selected configuration to the other device.

## Why

- Users set up a workout on the phone and start it on the wrist. Today they enter the values twice.
- Seconds Pro and other interval timers advertise watch sync of saved timers.
- Handoff needs no server and no account. It reuses the existing `WorkoutConfiguration`.

## Why not

- The repository has no presets. Settings and sessions live in memory only. Preset sync has nothing to sync until a presets feature ships. That feature is itself a product decision.
- Live session sync is hard. Each device derives time from its own `ContinuousClock` through `TimerClock`. The two clocks have different origins and no shared reference. A naive sync sends an elapsed value that is already stale on arrival.
- Both devices would play the 3-2-1 beeps and transition tones. Cue duplication needs a leader/follower rule, which the current `TimerSession` does not have.
- WatchConnectivity `sendMessage` needs the counterpart to be reachable. On the watch side that means the watch app is in the foreground. Background delivery methods are not timely enough for a 50 ms update loop.
- HealthKit mirroring requires an `HKWorkoutSession` on the watch and HealthKit authorization. AGENTS.md states the watch requests no HealthKit session. See `healthkit-workout-session.md`.
- CloudKit sync needs an iCloud entitlement, a network connection and a signed-in iCloud account. The app is described as offline.

## How

The steps below cover preset sync with WatchConnectivity, which is the simplest transport. CloudKit and key-value store are alternatives noted in the research section.

### Changes to this repository

- `FitnessTimer/Domain/WorkoutPreset.swift` (new): `struct WorkoutPreset: Codable, Equatable, Sendable` that wraps a `WorkoutConfiguration` and a name. Add a `Codable` conformance for `WorkoutConfiguration` that decodes through the throwing initializer.
- `FitnessTimer/Timing/PresetSyncing.swift` (new): `@MainActor protocol PresetSyncing { func publish(_ presets: [WorkoutPreset]) throws; var incoming: AsyncStream<[WorkoutPreset]> { get } }`.
- `FitnessTimer/Services/WatchConnectivityPresetSync.swift` (new): `final class` adapter that owns `WCSession.default`, conforms to `WCSessionDelegate`, decodes the `[String: Any]` payload inside the nonisolated delegate callback, then hops to `@MainActor` with a `Sendable` array of presets. Use `updateApplicationContext(_:)` because only the latest preset list matters.
- `FitnessTimer.xcodeproj/project.pbxproj`: verify `FitnessTimer/Services/WatchConnectivityPresetSync.swift` belongs to both app targets through synchronized-folder membership so they share one adapter. No entitlement is needed for WatchConnectivity. `WKRunsIndependentlyOfCompanionApp` is already `true`.
- `FitnessTimer/App/FitnessTimerApp.swift` and `FitnessTimerWatch/FitnessTimerWatchApp.swift`: inject the adapter into the preset store. Previews must inject a no-op fake.
- `FitnessTimerTests/PresetSyncTests.swift` (new): tests described below.
- A presets store and UI do not exist. They are a prerequisite and are out of scope here.

### Steps

1. RED: in `FitnessTimerTests/PresetSyncTests.swift`, encode a `[WorkoutPreset]` to a property-list dictionary and decode it again. Assert equality. Assert that a dictionary with `workSeconds: 0` for EMOM fails to decode with `ConfigurationError.invalidDuration`.
2. GREEN: add `WorkoutPreset` and the codec in `FitnessTimer/Domain/WorkoutPreset.swift`. Keep it pure and `Sendable` so `swift test` on macOS covers it.
3. RED: add a test that a preset store, given a fake `PresetSyncing`, calls `publish` once after `save(_:)` and replaces its list when the fake yields on `incoming`.
4. GREEN: implement the store and the `PresetSyncing` protocol. The fake lives in the test target.
5. REFACTOR: move dictionary key names into one `enum PresetSyncKey: String`.
6. Implement `WatchConnectivityPresetSync`. Guard `WCSession.isSupported()` because iPad returns `false`. Set the delegate before `activate()`. On iOS implement `sessionDidBecomeInactive(_:)` and `sessionDidDeactivate(_:)` and call `activate()` again in the second one. Delegate callbacks arrive on a non-main serial queue; do not touch MainActor state inside them.
7. Commit after each green step. Do not add a test that only proves the fake exists.

### Verification

- Run `Scripts/verify.sh`. Confirm `swift test -Xswiftc -warnings-as-errors` passes for the codec.
- Pair an iPhone simulator with a watch simulator in Xcode. Save a preset on the phone. Open the watch app and confirm the preset appears. Repeat in the other direction.
- Simulator delivery timing is not representative. Verify on paired physical devices before release and record the result.
- Confirm that the iPad build does not crash and shows no sync UI when `WCSession.isSupported()` is `false`.

## Research

### Platform availability

- WatchConnectivity: iOS 9+ and watchOS 2+. Not supported on iPad; `WCSession.isSupported()` returns `false`. Apple's `WCSession` page returned only a title through WebFetch; the WWDC15 transcript was used instead.
- `updateApplicationContext(_:)`: latest value only; the system picks a transfer time. `transferUserInfo(_:)`: queued and delivered in the background. `sendMessage(_:replyHandler:errorHandler:)`: needs `isReachable == true`; from iPhone to watch the watch app must be in the foreground.
- SwiftData with CloudKit: iOS 17+, watchOS 10+. Private database only. Attributes must be optional or have defaults, relationships must be optional and `@Attribute(.unique)` is not allowed. Violations fail silently. Apple's "Syncing model data across a person's devices" page returned only a title; third-party lab notes were used.
- `NSUbiquitousKeyValueStore`: 1 MB total per user, 1024 keys, 1 MB per value. A preset list of a few hundred bytes fits.
- HealthKit mirroring: `startMirroringToCompanionDevice(completion:)` on watchOS 10+ and iOS 17+. HealthKit launches the iPhone app in the background and gives it 10 seconds to start a Live Activity and register a handler. Data flows both ways with `sendData(toRemoteWorkoutSession:completion:)`. The phone can pause and resume.
- Handoff: `.userActivity(_:isActive:_:)` and `.onContinueUserActivity(_:perform:)` in SwiftUI. Needs the same iCloud account, Bluetooth and Wi-Fi on both devices.

### Entitlements, capabilities and Info.plist keys

- WatchConnectivity: none.
- CloudKit via SwiftData: new `.entitlements` files for both app targets with `com.apple.developer.icloud-services` = `CloudKit` and `com.apple.developer.icloud-container-identifiers` = `iCloud.dev.aquilon.fitnesstimer` (new container). Background Modes with `remote-notification` for push-driven sync. Signing must change in `FitnessTimer.xcodeproj/project.pbxproj`.
- Key-value store: `com.apple.developer.ubiquity-kvstore-identifier` entitlement.
- Handoff: `NSUserActivityTypes` array in the checked-in app Info.plist for the iOS target in `FitnessTimer.xcodeproj/project.pbxproj`.
- HealthKit mirroring: HealthKit capability and `NSHealthShareUsageDescription` / `NSHealthUpdateUsageDescription`. See `healthkit-workout-session.md`.

### App Review and policy notes

- No guideline blocks WatchConnectivity. Guideline 2.5.4 limits background modes to their intended purposes; `remote-notification` for CloudKit sync is an intended purpose.
- If sync ships, the README and AGENTS.md statements "no phone/watch session syncing" must change in the same commit. Marketing text must describe presets sync only, not session sync.

### Comparable implementations

- [Seconds Pro Interval Timer](https://www.intervaltimer.com/help/guides/apple-watch): the watch app runs independently and receives saved timers from the phone. The App Store listing notes only the first presets sync. The developer rebuilt the watch app for watchOS 26.
- [Apple, Build a multi-device workout app (WWDC23 10023)](https://nonstrict.eu/wwdcindex/wwdc2023/10023/): the reference design for live session sync with HealthKit mirroring and a Live Activity on the phone.
- [MilanistaDev/WatchConnectivitySampleForSwiftUI2](https://github.com/MilanistaDev/WatchConnectivitySampleForSwiftUI2): small SwiftUI sample that transfers data from the watch app to the phone in the background with WatchConnectivity.

### Open questions

- Which presets feature design will land first? Unknown; no plan exists under `plans/active/`.
- Should sync be opt-in? A toggle avoids surprise when a user has different presets per device.
- Does the Swift 6 strict concurrency build accept `WCSessionDelegate` conformance on a `final class` without `@unchecked Sendable`? Expected yes with nonisolated callbacks that only decode and forward. Verify in a spike before the RED step.

### Sources

- [WCSession, Apple Developer Documentation](https://developer.apple.com/documentation/watchconnectivity/wcsession) (title only through WebFetch)
- [Introducing Watch Connectivity, WWDC15 session 713 transcript](https://nonstrict.eu/wwdcindex/wwdc2015/713/)
- [Build a multi-device workout app, WWDC23 session 10023 transcript](https://nonstrict.eu/wwdcindex/wwdc2023/10023/)
- [stopMirroringToCompanionDevice(completion:), Apple Developer Documentation](https://developer.apple.com/documentation/healthkit/hkworkoutsession/stopmirroringtocompaniondevice(completion:))
- [ModelConfiguration.init(_:schema:isStoredInMemoryOnly:allowsSave:groupContainer:cloudKitDatabase:)](https://developer.apple.com/documentation/swiftdata/modelconfiguration/init(_:schema:isstoredinmemoryonly:allowssave:groupcontainer:cloudkitdatabase:))
- [Use Your Loaf, WWDC23 SwiftData lab notes](https://useyourloaf.com/blog/wwdc23-swiftdata-lab-notes/)
- [Hacking with Swift, How to sync SwiftData with iCloud](https://www.hackingwithswift.com/quick-start/swiftdata/how-to-sync-swiftdata-with-icloud)
- [Designing for key-value data in iCloud, Apple archive](https://developer.apple.com/library/content/documentation/General/Conceptual/iCloudDesignGuide/Chapters/DesigningForKey-ValueDataIniCloud.html)
- [Handling user activity, Apple Developer Documentation (WatchKit)](https://developer.apple.com/documentation/watchkit/handling-user-activity)
- [Apple Developer Forums, workout session mirroring failure on watchOS 26.0.2](https://developer.apple.com/forums/thread/804276)
