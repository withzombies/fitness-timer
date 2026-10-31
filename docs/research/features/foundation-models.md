# Foundation Models workout parsing

Apple's Foundation Models framework (iOS 26+) runs a 3B-parameter language model on device. The feature would turn a typed or spoken description such as "20 minute AMRAP" or "every minute for 12 minutes" into a `WorkoutConfiguration`. The framework needs no entitlement and no network. Recommendation: **Do not do now; low priority**. The stepper setup already covers the four modes with two or three numbers. iOS 27 App Intents schemas cover the voice case with less code and no model variance; see `app-intents-siri.md`.

## What

- A text field on the setup screen accepts a free-form phrase.
- `LanguageModelSession` with guided generation fills a `@Generable` draft type with mode, work seconds, rest seconds and rounds.
- The draft goes through the existing throwing `WorkoutConfiguration` initializer and the `WorkoutField.range(for:)` rules. Invalid output shows the same validation message as a bad stepper value.
- The feature hides itself when `SystemLanguageModel.default.availability` is not `.available`.

## Why

- Users who know CrossFit vocabulary can type "EMOM 12" faster than they can tap steppers.
- Inference is free, offline and private. Phrases never leave the device. This matches the app's offline positioning.
- Apple's September 2025 newsroom feature names SmartGym, 7 Minute Workout and Train Fitness as fitness apps that build workouts from natural language with this framework.

## Why not

- The setup problem is small. Each mode has at most three integers with fixed ranges. A language model adds latency and variance to a form that works.
- Availability is limited. The model runs only on Apple Intelligence devices with Apple Intelligence enabled and a supported device language. Many users would never see the feature.
- Output is not deterministic. `GenerationOptions(sampling: .greedy)` reduces variance but Apple updates the model with the OS. Unit tests cannot assert on model output.
- The watch target cannot use it. The framework is listed for iOS 26, iPadOS 26 and macOS 26. Watch users would get a different setup flow.
- Spoken input also needs speech recognition, microphone permission and a usage string. iOS 27 intent schemas let Siri handle "start a 20 minute AMRAP" without the app parsing speech at all.
- The 4096-token context window is not a constraint here, but model latency of hundreds of milliseconds to seconds is visible in a setup form.

## How

If the product decision changes, this is the minimal path.

### Changes to this repository

- `FitnessTimer/Domain/WorkoutPhrase.swift` (new): pure `struct WorkoutPhraseResult: Sendable, Equatable` with `mode: WorkoutMode`, `workSeconds: Int?`, `restSeconds: Int?`, `rounds: Int?`, and `func draft() -> WorkoutDraft` that writes the values into a `WorkoutDraft` so `draft.configuration()` validates ranges. Keep this file free of `FoundationModels` so `swift test` on macOS and the watch target compile it.
- `FitnessTimer/Timing/WorkoutPhraseParsing.swift` (new): `@MainActor protocol WorkoutPhraseParsing { var isAvailable: Bool { get }; func parse(_ phrase: String) async throws -> WorkoutPhraseResult }`.
- `FitnessTimer/Services/FoundationModelsPhraseParser.swift` (new, iOS target only): `import FoundationModels`; a `@Generable` struct with `@Guide(description:)` on each field and `@Guide(.range(1...99))` on rounds; `LanguageModelSession(instructions:)` created once; `respond(to:generating:)` with `GenerationOptions(sampling: .greedy)`; maps the generated struct to `WorkoutPhraseResult`. Exclude this iOS-only file from `FitnessTimerWatch` using its synchronized-folder membership exception in `FitnessTimer.xcodeproj/project.pbxproj`.
- `FitnessTimer/Features/WorkoutSetupView.swift`: add the phrase field and a progress indicator while `isResponding` is true. Show nothing when `isAvailable` is false.
- `FitnessTimer/App/FitnessTimerApp.swift`: inject the parser. `FitnessTimer/Features/TimerPreviews.swift`: inject a fake that returns a fixed result.
- `FitnessTimer.xcodeproj/project.pbxproj`: no entitlement. For spoken input add `NSMicrophoneUsageDescription` and `NSSpeechRecognitionUsageDescription` to the checked-in app Info.plist; this document does not recommend the spoken path.
- `FitnessTimerTests/WorkoutPhraseTests.swift` (new).

### Steps

1. RED: in `FitnessTimerTests/WorkoutPhraseTests.swift`, build `WorkoutPhraseResult(mode: .amrap, workSeconds: 1200, restSeconds: nil, rounds: nil)`. Assert `draft().configuration()` equals `try WorkoutConfiguration(mode: .amrap, workSeconds: 1200)`. Assert a result with `workSeconds: 4000` for AMRAP throws `ConfigurationError.outOfRange`.
2. GREEN: implement `WorkoutPhraseResult.draft()` with `WorkoutDraft.setText(_:for:)`. Missing values keep the mode defaults.
3. RED: add a setup view-model test with a fake `WorkoutPhraseParsing`. Assert that a successful parse replaces the draft and that a thrown error sets the validation message.
4. GREEN: wire the parser call behind the protocol. The fake is the only parser in unit tests.
5. REFACTOR: share the validation message path with the existing `WorkoutDraft.validationMessage`.
6. Implement `FoundationModelsPhraseParser`. Switch on `availability`; for `.unavailable(.deviceNotEligible)` hide the feature permanently, for `.modelNotReady` allow retry. Handle `LanguageModelSession.GenerationError` cases for guardrail violation, unsupported language and exceeded context window by throwing a user-facing error.
7. Commit after each green step.

### Verification

- Run `Scripts/verify.sh`. Unit tests must pass with the fake only.
- Manual check on an Apple Intelligence-capable simulator or device with Apple Intelligence on: type "every minute for 12 minutes", confirm EMOM 60 s × 12. Type "tabata", confirm Intervals 20/10 × 8 or a validation message. Type nonsense, confirm the message and no crash.
- Profile with the Foundation Models Instruments template. Record first-response latency.
- Set the device language to an unsupported one and confirm the field is hidden.
- The macOS `swift test` harness cannot load the framework. The simulator needs a host Mac that supports Apple Intelligence; record if that is unavailable.

## Research

### Platform availability

- iOS 26, iPadOS 26 and macOS 26 per Apple's newsroom. watchOS is not listed. The framework runs only when Apple Intelligence is enabled on an eligible device.
- `SystemLanguageModel.default.availability` returns `.available` or `.unavailable(reason)`. Reported reasons are `deviceNotEligible`, `appleIntelligenceNotEnabled` and `modelNotReady`. Apple's reference page returned only a title through WebFetch; third-party write-ups and the WWDC25 session notes were used.
- `SystemLanguageModel.default.supportedLanguages` lists supported locales at run time. A developer forum thread reports the model is unavailable when the device language is unsupported, for example Catalan.
- Context window: 4096 tokens shared between input and output, per an Apple forum answer.
- Guided generation uses constrained decoding; output is structurally valid but values are not guaranteed to be sensible. Do not describe JSON in the prompt.
- iOS 27 (WWDC26 iOS guide): multimodal prompts with images and Vision tools, Dynamic Profiles that swap models, tools and instructions mid-session, the Evaluations framework for testing AI features beyond unit tests, and a Language Model protocol that accepts cloud models such as Claude and Gemini. Apps in the App Store Small Business Program with fewer than 2 million first-time downloads get Private Cloud Compute inference at no cloud API cost. A cloud model breaks the offline promise and is not needed here.

### Entitlements, capabilities and Info.plist keys

- None for on-device inference.
- Spoken input: `NSMicrophoneUsageDescription` and `NSSpeechRecognitionUsageDescription`.
- Private Cloud Compute: program enrollment and configuration described in Apple's "Adding server-side intelligence with Private Cloud Compute"; not verified here.

### App Review and policy notes

- No guideline targets on-device Foundation Models use. Generated output here is four integers, so content-moderation guidelines do not apply in practice.
- Guideline 2.5.4 is not involved; there is no background mode.
- If a cloud provider is added later, guideline 5.1.1 data collection disclosure applies. Not recommended.

### Comparable implementations

- [SmartGym](https://www.apple.com/newsroom/2025/09/apples-foundation-models-framework-unlocks-new-intelligent-app-experiences/): the user describes a workout and the app returns sets, reps, rest times and equipment adaptation.
- [7 Minute Workout](https://www.apple.com/newsroom/2025/09/apples-foundation-models-framework-unlocks-new-intelligent-app-experiences/): builds workouts from natural-language requests such as avoiding exercises that aggravate an injury.
- [Train Fitness](https://www.apple.com/newsroom/2025/09/apples-foundation-models-framework-unlocks-new-intelligent-app-experiences/): substitutes exercises when equipment is unavailable and refines workouts from typed instructions.

### Open questions

- Which share of the app's users have Apple Intelligence enabled? Unknown; the app collects no analytics.
- Does `@Generable` on a type with `WorkoutMode` as an enum compile under Swift 6 strict concurrency without changes to `WorkoutMode`? Expected yes because `@Generable` supports enums, but verify in a spike.
- Does iOS 27 ship the intent schema domain that fits "start a timer"? See `app-intents-siri.md`.

### Sources

- [Meet the Foundation Models framework, WWDC25 session 286 notes](https://wwdcnotes.com/documentation/wwdc25-286-meet-the-foundation-models-framework/)
- [Meet the Foundation Models framework, WWDC25 session 286 video](https://developer.apple.com/videos/play/wwdc2025/286/)
- [Generating Swift data structures with guided generation, Apple Developer Documentation](https://developer.apple.com/documentation/foundationmodels/generating-swift-data-structures-with-guided-generation) (title only through WebFetch)
- [SystemLanguageModel.Availability.UnavailableReason, Apple Developer Documentation](https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel/availability-swift.enum/unavailablereason) (title only through WebFetch)
- [WWDC26 iOS guide, Apple Developer](https://developer.apple.com/wwdc26/guides/ios/)
- [Apple Newsroom, Foundation Models framework unlocks new intelligent app experiences](https://www.apple.com/newsroom/2025/09/apples-foundation-models-framework-unlocks-new-intelligent-app-experiences/)
- [Apple Developer Forums, WWDC25 Machine Learning and AI group lab summary](https://developer.apple.com/forums/thread/791086)
- [Apple Developer Forums, Foundation Models unavailable due to device language restriction](https://developer.apple.com/forums/thread/805378)
- [Create with Swift, Exploring the Foundation Models framework](https://createwithswift.com/exploring-the-foundation-models-framework/)
- [Build intelligent Siri experiences with App Schemas, WWDC26 session 240](https://developer.apple.com/videos/play/wwdc2026/240/)
