# Preset sync between iPhone and Apple Watch

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Needs product decision | iPhone, Apple Watch | Large | [Presets](presets.md) | Changes "no phone/watch sync" |

## Executive summary

Preset sync would put the presets you save on your iPhone onto your Apple Watch. You plan "Tabata 20/10 × 8" on the phone at home, leave the phone in the locker, and start the same preset from your wrist.

Today the two apps share nothing. Presets exist only on iPhone and iPad, and the watch keeps its own last setup for each mode. An athlete who trains with the watch alone must build the workout again on a small screen with the Digital Crown. This affects people who own both devices and train phone-free; it does not affect iPad-only coaches.

Recommendation: **needs a product decision**. The README and AGENTS.md promise "no phone/watch sync", and the privacy policy says the app does not copy values between devices. If the product owner lifts that promise, we propose the simplest form: one way, from iPhone to Apple Watch, over the direct phone-to-watch link, with no iCloud and no account. The effort is large because the watch needs a new preset list first, and sync timing can only be proved on paired physical devices.

The largest risk is trust. Sync that is late, partial or silently wrong is worse than no sync: the athlete starts the wrong workout and finds out mid-set. Both interval-timer apps we studied that sync presets to the watch list fixes to their preset lists in recent release notes. A one-way design with the phone as the only editor removes conflicts, which is the main source of those problems.

## Design guidance

This is proposed design. Nothing is built.

- **Where it appears.**
  - iPhone: no new screen. The Presets sheet adds one footer line under the Saved list when a paired watch has the app: "Also on your Apple Watch."
  - Apple Watch: a new **Presets** entry on the watch setup screen, below the mode picker. It opens a short list of preset names.
  - iPad: no change. iPad cannot pair with a watch.
- **Direction.** iPhone is the only editor. Save, rename and delete happen on the phone; the watch shows a read-only copy. The watch keeps its own per-mode setup as today.
- **States on Apple Watch.**
  - No presets received: "Save presets on your iPhone." No error tone.
  - List: one row per preset, name on top (Barlow, chalk `#F4F2EE`), summary below in Barlow Condensed digits, grey `#A3A09A`. Tap a row to load it into the watch setup; START stays the one start control, so a mis-tap on a small screen cannot start a workout.
  - Phone not reachable: show the last list received. Do not show a spinner or an error; the copy on the watch is complete and valid.
  - Phone app deleted or watch used alone: the last list stays until the watch app is deleted.
  - Updated: the list changes the next time the watch app opens or the system delivers the update. No banner.
  - During a workout: the list is not reachable and never changes the running workout.
- **States on iPhone.**
  - No watch, or watch app not installed: no footer line.
  - Watch paired with the app: the footer line above. Deleting a preset on the phone removes it from the watch; add a delete confirmation before sync ships (see [presets](presets.md)).
- **Copy.** Draft translations; a reviewer must check each one before it ships. Reuse "Presets" from the catalog.

  | English | de | es | fr | it | ja | ko | pt-BR | ru | zh-Hans | zh-Hant |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | Save presets on your iPhone. | Sichere Vorlagen auf deinem iPhone. | Guarda preajustes en tu iPhone. | Enregistrez des préréglages sur votre iPhone. | Salva i preset sul tuo iPhone. | iPhoneでプリセットを保存してください。 | iPhone에서 프리셋을 저장하세요. | Salve predefinições no seu iPhone. | Сохраняйте шаблоны на iPhone. | 请在 iPhone 上存储预设。 | 請在 iPhone 上儲存預設組。 |
  | Also on your Apple Watch. | Auch auf deiner Apple Watch. | También en tu Apple Watch. | Également sur votre Apple Watch. | Anche sul tuo Apple Watch. | Apple Watchにも表示されます。 | Apple Watch에도 표시됩니다. | Também no seu Apple Watch. | Также на Apple Watch. | 也会显示在 Apple Watch 上。 | 也會顯示在 Apple Watch 上。 |

- **Visual language.** Watch: black background, chalk text, orange `#FF6B1A` only for START and work, blue `#4DA3FF` only for rest. Rows use the full width; the tap target is the whole row.
- **Accessibility.** Each watch row is one VoiceOver element: name, mode and duration in words. Dynamic Type sizes must keep names readable; long names wrap to two lines, then truncate in the middle. Mode is always written, never shown by colour alone.
- **iPhone, iPad and Apple Watch.** Phone edits, watch reads, iPad is not part of this feature. A future iCloud design could include iPad; it is a separate decision.
- **What not to do.**
  - No two-way editing in the first version; conflicts are the main source of sync bugs.
  - No "Syncing…" spinners or error alerts on the watch.
  - Do not sync running sessions; that is [live session sync](live-session-sync.md).
  - Do not describe this as "sync" in marketing until it ships; then describe preset sync only.
  - Do not use iCloud for this version; it adds an account requirement and breaks the "nothing leaves the device" statement.
- **Human Interface Guidelines.** [iCloud](https://developer.apple.com/design/human-interface-guidelines/icloud): "People don’t need to know where content resides," and when sync is unavailable "you don’t need to display an alert". [Lists and tables, watchOS](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables): "When possible, limit the number of rows."

## Background

### What this feature enables

- **Phone in the locker.** Jade plans her week on the phone at breakfast and saves "Tabata 20/10 × 8". At the gym she leaves the phone in the locker, opens FIT TMR on her watch, picks the preset and taps START.
- **Running track.** Kai does Intervals 1:00 / 1:30 × 10 on the track with only his watch. He made the preset once on the phone; he does not set three steppers with the Digital Crown.
- **Coach's own training.** Lena edits her class presets on the phone. Her own training preset appears on her watch with no extra step.

**How the Apple technology works.** There are three transports.

- *WatchConnectivity* links an iPhone app with its watch app over Bluetooth or Wi-Fi, with no server and no account. `updateApplicationContext(_:)` sends the latest state and replaces any older state that is still waiting. `transferUserInfo(_:)` queues every dictionary and delivers them in order in the background. `sendMessage` is immediate but needs the other app to be reachable. iPad cannot pair with a watch. WatchConnectivity needs no entitlement.
- *CloudKit* (directly or through SwiftData) syncs through the person's iCloud account. It needs network, an iCloud sign-in and entitlements.
- `NSUbiquitousKeyValueStore` is a small iCloud key-value store (1 MB per user). It also needs iCloud.

### How other apps do it

- **Seconds Pro Interval Timer (Runloop).** The App Store listing says "Timers you build on the phone sync to the wrist" and the watch "fetches whatever it is missing from iPhone each time the watch app opens"; a "Request Sync" control sits at the top of the watch settings. Version 3.24 (November 2025) rebuilt the watch app "from the ground up"; 3.24.1 fixed "Apple Watch timer sort order"; a user review says timers in a folder did not show on the watch. What to copy: phone builds, watch receives, refresh on open. What to avoid: a manual "Request Sync" button, which shows that automatic sync was not trusted; nested data (folders) that the watch cannot show.
- **Interval Timer Plus (Su-Au Hwang).** Version 2.2.7 notes say "All your presets sync between your Apple Watch and iPhone," edits on iPhone "will sync to Apple Watch automatically," and the standalone watch app can change presets without the phone. Version 2.2.9 fixed a bug where the main screen did not show preset edits until restart. What works: automatic, no setup. What to avoid in a first version: two-way editing and its conflict cases.
- **SmartWOD Timer.** Version 1.44.1 notes say "You can now start a workout directly from your Apple Watch — no phone needed." One review says "Nothing syncs with my phone unless it's controlled by my phone to start with." Lesson: say clearly what is shared and what is not.
- **Apple sample "Transferring data with Watch Connectivity".** Shows `updateApplicationContext(_:)`, `transferUserInfo(_:)` and `sendMessage`, and how to complete every WatchConnectivity background task on the watch. Apple says: "Use a physical iPhone and Apple Watch to test this sample code project."

**Lessons for FIT TMR**

- One way, phone to watch, latest state only. `updateApplicationContext(_:)` matches this exactly.
- Read the received state again each time the watch app opens.
- Keep the payload flat: a list of named configurations, no folders.
- Plan device testing from the start; simulators do not show real delivery timing.

### Why we would do it

- People set up a workout on the phone and start it on the wrist. Today they enter the values twice, the second time on a small screen.
- The watch app runs on its own (`WKRunsIndependentlyOfCompanionApp`), so a preset list makes phone-free training easier.
- Competing interval timers advertise watch sync of saved timers.
- WatchConnectivity needs no account, no network and no entitlement.

### Why we might not

- It changes the README, AGENTS.md and privacy-policy statements ("no phone/watch sync", "does not copy them between devices").
- The watch has no preset screen. Sync needs a watch preset UI first.
- Delivery timing is not under our control and cannot be proved in simulators.
- CloudKit sync would need an iCloud entitlement, a network connection and a signed-in iCloud account. The app is described as offline.
- Marketing text must describe preset sync only, not session sync.

### How it fits FIT TMR today

- Presets exist on iPhone and iPad (see [presets](presets.md)): `FitnessTimer/Domain/WorkoutPreset.swift` (`WorkoutPreset` and `WorkoutPresets` are `Codable`; decoding is validated and lossy) and `FitnessTimer/Persistence/WorkoutLibrary.swift`.
- The watch compiles the same domain and persistence code (`FitnessTimerWatch/FitnessTimerWatchApp.swift` creates a `WorkoutLibrary`), but has no preset screen. `FitnessTimer/Features/PresetsView.swift` is excluded from the watch target.
- `Configuration/FitnessTimerWatch-Info.plist` sets `WKRunsIndependentlyOfCompanionApp`.
- No code imports WatchConnectivity.
- `Marketing/AppStore/privacy-policy.md`: "The iPhone or iPad app and the Apple Watch app each keep their own values. The app does not copy them between devices."

## Technical plan

The steps below cover one-way preset sync with WatchConnectivity, the simplest transport. CloudKit and the key-value store are alternatives in the Research section.

### Changes to this repository

- `FitnessTimer/Domain/WorkoutPreset.swift`: exists. `WorkoutPreset`, `WorkoutPresets` and `WorkoutConfiguration` are already `Codable`; decoding goes through the validated path.
- `FitnessTimer/Persistence/PresetSyncing.swift` (new): `@MainActor protocol PresetSyncing { func publish(_ presets: WorkoutPresets); var incoming: AsyncStream<WorkoutPresets> { get } }`. The Persistence folder is compiled by SwiftPM, the iPhone app and the watch app.
- `FitnessTimer/Services/WatchConnectivityPresetSync.swift` (new): a `final class` adapter that owns `WCSession.default`, conforms to `WCSessionDelegate`, decodes the payload inside the nonisolated delegate callback, then hops to `@MainActor` with a `Sendable` `WorkoutPresets`. Use `updateApplicationContext(_:)` because only the latest list matters. On the watch, read `receivedApplicationContext` at launch. The Services folder is compiled by both app targets (only the files listed in the watch membership exceptions are excluded) and is excluded from SwiftPM.
- `FitnessTimer/Persistence/WorkoutLibrary.swift`: publish after each save, rename and delete on iPhone; replace the stored list on the watch when `incoming` yields.
- `FitnessTimer/App/FitnessTimerApp.swift` and `FitnessTimerWatch/FitnessTimerWatchApp.swift`: inject the adapter. Previews and UI tests inject a no-op fake.
- `FitnessTimerWatch/WatchPresetsView.swift` (new) and an entry point in `FitnessTimerWatch/WatchTimerRootView.swift`; a preview in `FitnessTimerWatch/WatchPreviews.swift`.
- `FitnessTimerTests/PresetSyncTests.swift` (new).
- `README.md`, `AGENTS.md`, `Marketing/AppStore/` (listing, privacy policy, support): change the sync statements in the same commit.

### Steps

1. RED: in `FitnessTimerTests/PresetSyncTests.swift`, encode a `WorkoutPresets` to a property-list dictionary and decode it again. Assert equality. Assert that an entry with `workSeconds: 0` for EMOM is dropped and the other entries are kept.
2. GREEN: add the codec next to `WorkoutPresets`. Keep it pure and `Sendable` so `swift test` on macOS covers it.
3. RED: with a fake `PresetSyncing`, assert that `WorkoutLibrary` calls `publish` once after save, rename and delete, and replaces its list when the fake yields on `incoming`.
4. GREEN: implement the protocol and wire it into `WorkoutLibrary`. The fake lives in the test target.
5. REFACTOR: move dictionary key names into one `enum PresetSyncKey: String`.
6. Implement `WatchConnectivityPresetSync`. Guard `WCSession.isSupported()`; iPad returns `false`. Set the delegate before `activate()`. On iOS implement `sessionDidBecomeInactive(_:)` and `sessionDidDeactivate(_:)`, and call `activate()` again in the second one. Check `isPaired` and `isWatchAppInstalled` before sending. Delegate callbacks arrive on a background thread; do not touch MainActor state inside them.
7. Build the watch list with a UI test that launches with an in-memory store and injected presets, and finds rows by accessibility identifier.
8. Commit after each green step. Do not add a test that only proves the fake exists.

### Verification

- Run `Scripts/verify.sh`. Confirm that `swift test -Xswiftc -warnings-as-errors` passes for the codec.
- Pair an iPhone simulator with a watch simulator in Xcode. Save a preset on the phone. Open the watch app and confirm the preset appears. Delete it on the phone and confirm it disappears.
- Simulator delivery timing is not representative. Verify on paired physical devices before release and record the result honestly.
- Confirm that the iPad build does not crash and shows no sync text when `WCSession.isSupported()` is `false`.

## Research

### Platform availability

- WatchConnectivity: iOS 9+ and watchOS 2+. iPad cannot pair with a watch; `WCSession.isSupported()` returns `false` there (WWDC15 session 713). Apple's `WCSession` page now lists iPadOS in its availability metadata, so check `isSupported()` at run time instead of the platform.
- `updateApplicationContext(_:)`: "overwrites the previous data dictionary, so use this method when your app needs only the most recent data values." `transferUserInfo(_:)`: queued, delivered in order, continues when the app is suspended. `sendMessage(_:replyHandler:errorHandler:)`: needs `isReachable == true`; from iPhone to watch the watch app must be in the foreground. Apple: "background transfers are not delivered immediately."
- On the watch, every `WKWatchConnectivityRefreshBackgroundTask` must be completed, or the app uses up its background budget and crashes (Apple sample).
- SwiftData with CloudKit: iOS 17+, watchOS 10+. Private database only. Attributes must be optional or have defaults, relationships must be optional, and `@Attribute(.unique)` is not allowed. Violations fail silently.
- `NSUbiquitousKeyValueStore`: 1 MB total per user, 1024 keys, 1 MB per value. A preset list of a few hundred bytes fits.

### Entitlements, capabilities and Info.plist keys

- WatchConnectivity: none.
- CloudKit: new `.entitlements` files for both app targets with `com.apple.developer.icloud-services` = `CloudKit` and `com.apple.developer.icloud-container-identifiers` = `iCloud.dev.aquilon.fitnesstimer` (new container). Background Modes with `remote-notification` for push-driven sync. Signing changes in `FitnessTimer.xcodeproj/project.pbxproj`.
- Key-value store: `com.apple.developer.ubiquity-kvstore-identifier` entitlement.

### App Review and policy notes

- No guideline blocks WatchConnectivity. Guideline 2.5.4 limits background modes to their intended purposes; `remote-notification` for CloudKit sync is an intended purpose.
- If sync ships, the README and AGENTS.md statements and the privacy policy must change in the same commit. Marketing text must describe preset sync only, not session sync.

### Open questions

- Should sync be opt-in? HIG (iCloud) says people expect sync to work automatically. Proposal: automatic, one way, no toggle. Product decision.
- Should the watch be able to save its own presets later? Two-way sync needs a conflict rule.
- Does the Swift 6 strict concurrency build accept `WCSessionDelegate` conformance on a `final class` without `@unchecked Sendable`? Expected yes with nonisolated callbacks that only decode and forward. Verify in a spike before the RED step.

### Sources

Read on 2026-10-31:

- [WCSession (Apple)](https://developer.apple.com/documentation/watchconnectivity/wcsession)
- [Transferring data with Watch Connectivity (Apple sample)](https://developer.apple.com/documentation/watchconnectivity/transferring-data-with-watch-connectivity)
- [iCloud, Human Interface Guidelines (Apple)](https://developer.apple.com/design/human-interface-guidelines/icloud)
- [Lists and tables, Human Interface Guidelines (Apple)](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables)
- [Seconds Pro Interval Timer, App Store listing](https://apps.apple.com/us/app/seconds-pro-interval-timer/id363978811)
- [Interval Timer Plus, App Store listing](https://apps.apple.com/us/app/id1554256831)
- [SmartWOD Timer, App Store listing](https://apps.apple.com/us/app/smartwod-timer-wod-timer/id1248966041)

Read for the earlier version of this document:

- [Introducing Watch Connectivity, WWDC15 session 713 transcript](https://nonstrict.eu/wwdcindex/wwdc2015/713/)
- [ModelConfiguration.init(_:schema:isStoredInMemoryOnly:allowsSave:groupContainer:cloudKitDatabase:)](https://developer.apple.com/documentation/swiftdata/modelconfiguration/init(_:schema:isstoredinmemoryonly:allowssave:groupcontainer:cloudkitdatabase:))
- [Use Your Loaf, WWDC23 SwiftData lab notes](https://useyourloaf.com/blog/wwdc23-swiftdata-lab-notes/)
- [Hacking with Swift, How to sync SwiftData with iCloud](https://www.hackingwithswift.com/quick-start/swiftdata/how-to-sync-swiftdata-with-icloud)
- [Designing for key-value data in iCloud, Apple archive](https://developer.apple.com/library/content/documentation/General/Conceptual/iCloudDesignGuide/Chapters/DesigningForKey-ValueDataIniCloud.html)
- [MilanistaDev/WatchConnectivitySampleForSwiftUI2 (GitHub)](https://github.com/MilanistaDev/WatchConnectivitySampleForSwiftUI2)
