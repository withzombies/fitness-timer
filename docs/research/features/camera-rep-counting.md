# Camera rep counting

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Set aside | Do not do | iPhone, iPad | Large | None | None |

## Executive summary

The athlete props the phone up, works, and the phone counts the reps. Nobody has to tap the round counter with chalky hands.

The idea helps one person: the athlete in an AMRAP who loses count of rounds. Today FIT TMR asks that person to tap a large button after each round. The other modes count time, not reps, so they gain nothing.

We recommend that we do not build it. The camera needs a full-body view, good light and a phone propped at the right distance. A gym rarely gives all three. Apple's counter works best on simple, even movements at about one rep per second. CrossFit movements such as thrusters, box jumps and burpees need custom training data. A count that is wrong during a timed workout frustrates more than a missed tap. The Apple Watch app cannot run it. The work is large: a new permission, a new screen, training data and a device pilot.

The largest cost is the screen. FIT TMR shows a large clock that you read from across the room. A camera feature needs a viewfinder, or at least a body-position guide, and both compete with the clock.

We reopen this only if the product adds per-movement rep tracking and a pilot on three common movements gives an accuracy that the team accepts. Then it is a separate, iPad-first feature.

## Design guidance

If this feature is reopened, a design must get these points right:

- **Entry point.** The athlete turns the camera on with a clear control in AMRAP setup. Never start the camera at launch or on START.
- **Permission.** Ask for camera access only when the athlete turns the feature on. The purpose string is one plain sentence, for example "FIT TMR uses the camera to count your rounds. Video stays on this device." Explain that video never leaves the device.
- **Setup state.** Before the lead-in, show a body-position guide: "Step back until your whole body is in the frame." Show a ready mark when the body is found. Do not start the workout until the athlete taps START.
- **Running state.** The clock stays the largest element. A small camera tile or a pose outline may sit at the edge. Show the count as a suggestion with the manual add and remove buttons next to it, so the athlete can always correct it.
- **Paused and finished states.** Stop the camera when the workout pauses or ends. Show a clear "camera off" state.
- **Denied or unavailable.** If access is denied, or the device has no usable camera, the manual round counter works as today. Show one line with a link to Settings. Never block the workout.
- **Lost tracking.** When the body leaves the frame, say so in words ("Can't see you") and keep the last count. Do not guess.
- **Visual language.** Near-black background (`#0B0B0C`), chalk text (`#F4F2EE`), orange for work (`#FF6B1A`), blue for rest (`#4DA3FF`), Barlow for text and Barlow Condensed for digits. Controls stay large enough for a sweaty hand.
- **Accessibility.** VoiceOver reads the count and the tracking state. Do not show tracking state in colour alone. Respect Reduce Motion for the pose outline. Support Dynamic Type.
- **Copy.** Short and verb first: "Count with camera", "Step back", "Can't see you". All text goes through the String Catalog in all 11 languages.
- **Devices.** iPad first: it has a larger screen to show both clock and camera tile, and it stands on a bench more easily. iPhone second. Apple Watch: not available. Apple Vision Pro: device cameras are not available to compatible apps.
- **What not to do.** Do not replace the manual counter. Do not record or save video. Do not count reps in modes that count time only.
- **HIG.** [Privacy](https://developer.apple.com/design/human-interface-guidelines/privacy).

What the current app does instead: AMRAP shows a large round counter that adds one round per tap, and a smaller "Remove a round" button. The athlete taps once per round. The count works on iPhone, iPad and Apple Watch and needs no permission.

## Background

### What this feature enables

- An athlete does a 12-minute AMRAP of air squats and push-ups in a garage gym. The iPad stands on a bench. The app counts the squats so the athlete does not lose track.
- A coach films one athlete from the side during a test set. The count shows on the screen and the coach checks it after the set.
- A home athlete does jumping jacks in good light with nobody else in the frame. This is the case that works best.

How the Apple technology works, in plain words. The Vision framework finds a person's body joints (wrists, knees, hips) in each camera frame. Apple's Create ML Components framework adds a *repetition counter*: it looks at about three seconds of body poses at a time and returns a running total of repeated movements. It does not need to know the movement name. Apple's sample says the counter handles "arbitrary body moves that occur at moderate speed", about one rep per second, such as jumping jacks. Slower movements, such as push-ups at about one rep in three seconds, need the frames thinned out first. An *action classifier*, trained in Create ML from labelled video clips, can name the movement ("squat", "lunge"). Apple suggests about 50 clips per movement, with one person in each clip and the whole body visible. All of this runs on the device.

### How other apps do it

- **Apple sample code, "Counting human body action repetitions in a live video feed"** ([developer.apple.com](https://developer.apple.com/documentation/createmlcomponents/counting-human-body-action-repetitions-in-a-live-video-feed)). It shows a full-screen camera in portrait with a pose wireframe and the count on top. It picks the most prominent person, usually whoever is closest to the camera. It asks for "the person's full body … visible in bright environments". *What works:* no training data for simple movements. *Avoid:* the full-screen viewfinder; it leaves no room for a workout clock. A developer who ran the sample on an iPhone SE (A15) wrote that it "was extremely inconsistent in tracking reps" ([Apple Developer Forums](https://developer.apple.com/forums/thread/708024)). The thread has no fix.
- **Repito: Push-ups & Squats AI** ([App Store](https://apps.apple.com/us/app/-/id6761841062)). It counts two movements only, push-ups and squats, with on-device pose detection: "Your camera feed never leaves your phone." It counts only full-range reps: "Half reps don't make the cut." *What works:* a narrow scope and a clear privacy promise. *Copy:* say where video goes. *Note:* the listing gives no phone placement guidance.
- **Setshot** ([App Store](https://apps.apple.com/us/app/setshot/id6763389335)). It counts push-ups, pull-ups, squats, sit-ups and dips. The athlete places the phone to the side and presses record. An on-screen guide zone shows where to stand. *What works:* the position guide. *Avoid:* the listing names no way to correct a wrong count, and release notes mention fixes for fast reps that were not counted.
- **PushPush: AI Push-Up Coach** ([App Store](https://apps.apple.com/app/id1621912530)). It counts push-ups from the front camera by face detection. A "push-up detection height" setting goes from 1 to 100. A reviewer reported that the camera sometimes did not find the face, and the developer pointed to that setting. *Lesson:* even one movement needs a tuning control and support effort.

Lessons for FIT TMR:

- Every shipping counter we found limits itself to a few simple movements. None claims CrossFit movements such as thrusters or box jumps.
- Placement and light decide accuracy. Apps need a position guide, and users still need help.
- A correction path is necessary. FIT TMR already has one: the manual add and remove round buttons.
- Privacy copy matters. Say that video stays on the device.

### Why we would do it

- It removes one tap per round in AMRAP.
- All processing stays on the device; no account or network is needed.
- The counter needs no training data for simple, even movements.
- The pose and counter APIs exist on iOS 16 and later, so the iOS 26 minimum is not a problem.

### Why we might not

These are the reasons the feature was set aside.

- The app's modes count time, not reps. Only AMRAP has a manual count, and that count is rounds, not repetitions. One AMRAP round often holds several movements, so a rep count does not map to rounds.
- Camera use needs a camera usage description, a phone propped up with a full-body view, and good light.
- CrossFit movements such as thrusters and box jumps need custom training data. Apple's counter targets moderate-speed, repetitive movement. Apple suggests about 50 video clips per movement for a classifier.
- Accuracy failures during a timed workout frustrate more than a missed tap. A public report says Apple's own sample was inconsistent on a current iPhone.
- The watch target cannot run it. The repetition counter is not available on watchOS.
- Camera capture conflicts with the current screen design, which shows a large clock, not a viewfinder.
- A compatible iPad app on Apple Vision Pro has no access to the device cameras.

### How it fits FIT TMR today

- The AMRAP round count lives in `TimerSession` (`FitnessTimer/Timing/TimerSession.swift`). `addRound()` and `removeRound()` change the count only in AMRAP, only while the workout runs or is paused. `addRound()` also ignores taps during the lead-in.
- The round counter button ("Add round" for VoiceOver) and the "Remove a round" button are in `FitnessTimer/Features/RunningWorkoutView.swift`.
- `Configuration/FitnessTimer-Info.plist` has no camera usage description. The app imports no camera or Vision framework.
- The watch app (`FitnessTimerWatch/`) has its own round controls and no camera.

## Technical plan

What it would take, as a separate iPad-first feature:

1. Pilot first, outside the app. Run Apple's sample on an iPad and an iPhone with three common movements (for example air squats, push-ups and jumping jacks). Record the count error per set in a gym-like room. Decide the accepted error before the pilot.
2. Add `NSCameraUsageDescription` to `Configuration/FitnessTimer-Info.plist`, with the text in the String Catalog for all languages.
3. Add a small injected interface for rep counts (new), for example a `RepCounting` protocol that publishes a cumulative count and a tracking state. Keep it `@MainActor` for the UI side; run the camera and Create ML pipeline off the main actor.
4. Add a pure, `Sendable` domain type (new) that turns a stream of cumulative counts into a round suggestion for a given reps-per-round value. Keep the manual `addRound()` and `removeRound()` as the source of truth; the camera only suggests.
5. Add the camera adapter (new) with Create ML Components: camera frames, pose extraction, pose selection, sliding window, repetition counter.
6. Add the setup control, position guide and running tile to `FitnessTimer/Features/` views. Exclude the files from the watch target.
7. Add previews with a fake counter. Previews must never open the camera.

RED–GREEN–REFACTOR:

- RED: a unit test feeds the domain type a recorded sequence of cumulative counts and asserts the round suggestions. GREEN: implement the type. REFACTOR: share fixtures.
- RED: a `TimerSession` test with a fake counter asserts that a suggestion never changes the count without the athlete's tap (or with it, if the design approves auto-count). GREEN: wire the fake.
- RED: a UI test asserts that the manual counter still works when camera access is denied. GREEN: handle the denied state.

Verification: `Scripts/verify.sh`; the device pilot with recorded error rates; physical-device checks of light, distance and two people in frame. The simulator has no camera, so report device results honestly.

When to revisit: only if a product decision adds per-movement rep tracking, and a pilot with the repetition counter on three common movements reaches an accuracy the team accepts. Then build it as a separate iPad-first feature.

## Research

### Platform availability

- `HumanBodyActionCounter` (Create ML Components): iOS 16+, iPadOS 16+, Mac Catalyst 16+, macOS 13+, tvOS 16+, visionOS 1+. Not watchOS.
- `HumanBodyPoseExtractor`: the same list. It uses Vision body pose detection.
- `VNDetectHumanBodyPoseRequest` (Vision): the per-frame body joints that the action classifier sample uses (iOS 14+ in the WWDC20 sample).
- The counter takes windows of 90 poses. The sliding window stride sets how often the count updates; Apple's sample uses a stride of 5. At 30 frames per second the count can update every few frames.
- A downsampler lets the counter follow slower movements: a factor of three handles about one rep in three seconds.
- Compatible iPad apps on Apple Vision Pro cannot capture video or photos from the device cameras.

### Entitlements, capabilities and Info.plist keys

- `NSCameraUsageDescription` in `Configuration/FitnessTimer-Info.plist`.
- No entitlement.
- A custom action classifier adds a Create ML model to the app bundle.

### App Review and policy notes

- The purpose string must say clearly how the app uses the camera.
- Ask for camera access only when the athlete turns the feature on, not at launch.
- Process video on the device. If video never leaves the device, the privacy label does not change; confirm before release.

### Open questions

- What count error is acceptable during a timed AMRAP? Not decided.
- Should the camera count reps or rounds? One round can hold several movements.
- Does the counter work with two athletes in frame in a real gym? The sample picks the most prominent person; not verified.
- Does camera processing keep the screen-awake and audio cue timing correct on older devices? Not verified.

### Sources

- [HumanBodyActionCounter, Apple Developer Documentation](https://developer.apple.com/documentation/createmlcomponents/humanbodyactioncounter)
- [HumanBodyPoseExtractor, Apple Developer Documentation](https://developer.apple.com/documentation/createmlcomponents/humanbodyposeextractor)
- [Counting human body action repetitions in a live video feed, Apple sample code](https://developer.apple.com/documentation/createmlcomponents/counting-human-body-action-repetitions-in-a-live-video-feed)
- [Build an Action Classifier with Create ML, WWDC20 session 10043](https://developer.apple.com/videos/play/wwdc2020/10043/)
- [Compose advanced models with Create ML Components, WWDC22 session 10020](https://developer.apple.com/videos/play/wwdc2022-10020)
- [Apple Developer Forums, poor performance of the repetition counting sample](https://developer.apple.com/forums/thread/708024)
- [Determining whether to bring your app to visionOS, Apple Developer Documentation](https://developer.apple.com/documentation/visionos/determining-whether-to-bring-your-app-to-visionos)
- [Privacy, Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/privacy)
- [Repito: Push-ups & Squats AI on the App Store](https://apps.apple.com/us/app/-/id6761841062)
- [Setshot on the App Store](https://apps.apple.com/us/app/setshot/id6763389335)
- [PushPush: AI Push-Up Coach on the App Store](https://apps.apple.com/app/id1621912530)
