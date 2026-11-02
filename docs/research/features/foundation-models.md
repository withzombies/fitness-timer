# Foundation Models workout parsing

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Not now | iPhone, iPad (Apple Intelligence devices only) | Medium | None | None |

## Executive summary

An athlete could type "EMOM 12" or "20 minute AMRAP" and the app would fill in the workout for them. Apple's on-device language model would read the phrase, with no network and no cost.

The problem is small. Each FIT TMR mode needs at most three numbers, and the steppers already set them in a few taps. A coach who thinks in CrossFit terms must translate "Tabata" into 20 seconds work, 10 seconds rest, 8 rounds. That takes a few seconds today.

Recommendation: not now. The setup form already works, and a language model adds wait time and unpredictable results to it. The feature would reach only people with Apple Intelligence turned on, in a supported language, and never on Apple Watch. Spoken requests ("start a 20 minute AMRAP") are better served by Siri through [App Intents](app-intents-siri.md), with less code and no model. The effort would be about a week. The open decision is whether typed workout phrases matter enough to users to justify a feature that many of them will never see.

The largest risk is trust. If the model reads "EMOM 12" as twelve minutes of one round, the athlete starts the wrong workout. Any design must show the result and let the person check it before START.

## Design guidance

This feature is not built. The guidance below is for a future design.

- **Where it appears.** One text field at the top of the iPhone and iPad setup screen, above the mode picker. Placeholder: "Describe a workout". A "Fill in" button beside it. Never on Apple Watch.
- **States.**
  - *Unavailable* (device not eligible, Apple Intelligence off, or language not supported): hide the field. The setup screen looks as it does today.
  - *Model not ready* (still downloading): show the field disabled with "Not available yet. Try again later."
  - *Working:* a small progress indicator in the button. The steppers stay usable.
  - *Filled:* the app switches to the mode and fills the fields. Show one line, such as "Filled in EMOM: 12 × 1:00". The person checks and taps START. Never start the workout automatically.
  - *Failed or out of range:* show the same validation message as a bad stepper value, or "Could not read that. Set it below." Keep the typed text.
  - *Undo:* one tap returns the fields to their earlier values.
- **Copy.** Short, verb first: "Describe a workout", "Fill in", "Could not read that. Set it below." Every string goes through the String Catalog with a reviewed translation in all 11 languages. The field appears only when the on-device model supports the device language; check this at run time, because this document does not confirm which of the 11 languages the model supports.
- **Visual language.** The field uses the setup surface colours on near-black `#0B0B0C`, with chalk text `#F4F2EE`. The button uses orange `#FF6B1A` only while it has text to read. Values that the model filled appear in the normal Barlow Condensed digits, the same as typed values. Keep the controls large enough for a sweaty hand.
- **Accessibility.** The field has a VoiceOver label ("Describe a workout") and a hint. After a fill, post a VoiceOver announcement with the result. Respect Dynamic Type. Do not animate the fields on fill when Reduce Motion is on. Do not show the result by colour alone.
- **iPhone, iPad and Apple Watch.** Same field on iPhone and iPad. Apple Watch has no Foundation Models support, so its setup stays as it is.
- **What not to do.**
  - Do not start a workout from model output without the person seeing the values.
  - Do not use AI sparkle styling or claim the app is "smart"; say plainly what the field does.
  - Do not send phrases to a server.
  - Do not replace the steppers. The form must work fully without the model.
- **Human Interface Guidelines:** [Generative AI](https://developer.apple.com/design/human-interface-guidelines/generative-ai). It says to keep people in control, to let them dismiss, revert or retry results, to offer a non-AI fallback, and to say clearly where the app uses AI.

## Background

### What this feature enables

- **Coach before class.** The whiteboard says "EMOM 12: 5 power cleans". The coach types "EMOM 12" and checks that the app shows 12 rounds of 1:00.
- **Home athlete.** Someone types "tabata" and gets Intervals with 20 seconds work, 10 seconds rest and 8 rounds, without remembering the numbers.
- **Interval runner.** A runner types "8 × 400 m with 90 s rest". The model cannot know the run time, so the app fills what it can and asks the person to set the rest.

**The Apple technology, in plain words.** Apple's Foundation Models framework (iOS 26) gives apps the same on-device language model that Apple Intelligence uses, about 3 billion parameters. The app gives the model short instructions and the person's text. With "guided generation" the app describes the exact shape of the answer (a mode and three numbers), and the model fills only that shape. The answer always has the right shape, but the values can still be wrong. All work stays on the device: no network, no cost, no data leaves the phone. It works only on Apple Intelligence devices with Apple Intelligence on and a supported language. The model can change when Apple updates the OS.

### How other apps do it

- **SmartGym.** Apple's newsroom says SmartGym uses the Foundation Models framework so people can "describe a workout and turn it into a structured routine with sets, reps, rest times, and equipment adaptation." *Works:* free text to structured fields, on device. *Copy:* the structured result. *Avoid:* SmartGym plans whole routines; FIT TMR needs only three numbers.
- **7 Minute Workout and Train Fitness.** The same newsroom article says 7 Minute Workout lets people "create dynamic workouts using natural language", and Train Fitness recommends a next exercise "when the required equipment is unavailable". People can refine results with more instructions. *Copy:* refining by typing again. *Lesson:* these apps generate exercises, which is a larger problem than a timer has.
- **SnapWOD.** The product page says it reads a photo of the whiteboard, a screenshot or pasted text, and parses EMOM, AMRAP, intervals, Tabata and multi-part sessions into timer blocks. "You always see a preview first and can adjust any time before you start." Its "device mode" reads simple workouts offline; its "smart mode" needs an internet connection and has a monthly limit. *Copy:* the preview before START, and a simple offline reader for common formats. *Avoid:* a server dependency and usage limits.
- **RepCue: HIIT Workout Timer.** The App Store page says people can "Type a workout plan in plain text and turn it into editable steps", and "review the generated steps, then create them as-is or edit before saving." It also offers line-by-line text import. The page does not say if the AI runs on device. *Copy:* editable output.

**Lessons for FIT TMR**

- Always show the result and let the person edit it before START.
- A simple rule-based reader may handle "EMOM 12" and "Tabata" without a model, offline, on every device. Compare that option first.
- Photo and multi-part parsing solve a larger problem than FIT TMR's four modes.
- Keep it on device to match the app's offline promise.

### Why we would do it

- People who know CrossFit terms can type "EMOM 12" faster than they tap steppers.
- On-device inference is free, offline and private.
- Comparable timer apps now offer text-to-timer setup, so users may come to expect it.

### Why we might not

- The setup problem is small: at most three whole numbers in fixed ranges.
- Limited reach: Apple Intelligence devices only, with Apple Intelligence on and a supported device language. No Apple Watch.
- Results are not deterministic. Greedy sampling reduces variance, but Apple updates the model with the OS, so unit tests cannot check model output.
- The model takes from hundreds of milliseconds to seconds to answer, which is visible in a setup form.
- Spoken input also needs speech recognition, a microphone permission and usage text. Siri with App Intents handles "start a 20 minute AMRAP" without the app reading speech.
- Every new string needs reviewed translations in 11 languages.

### How it fits FIT TMR today

- `FitnessTimer/Domain/WorkoutDraft.swift` holds the setup values as whole numbers. `WorkoutDraft.set(_:for:)` writes a field and snaps it onto the field's step and limits with `WorkoutField.clamped(_:for:)`, so a draft can always start. The setup screen has no error text.
- `WorkoutField.range(for:)` in the same file holds the ranges (for example rounds 1–99, AMRAP time cap 5–3600 seconds).
- `FitnessTimer/Domain/WorkoutConfiguration.swift` has the throwing `WorkoutConfiguration` initializer and `ConfigurationError.outOfRange`.
- Any model output would go through this same path. No Foundation Models code exists.

## Technical plan

If the product decision changes, this is the minimal path.

### Changes to this repository

- `FitnessTimer/Domain/WorkoutPhrase.swift` (new): a pure `struct WorkoutPhraseResult: Sendable, Equatable` with `mode: WorkoutMode`, `workSeconds: Int?`, `restSeconds: Int?`, `rounds: Int?`, and `func draft() -> WorkoutDraft` that writes the values into a `WorkoutDraft`. The draft clamps each value to its field's limits, so check the ranges before the values reach it. Keep this file free of `FoundationModels`, so `swift test` on macOS and the watch target compile it.
- `FitnessTimer/Timing/WorkoutPhraseParsing.swift` (new): `@MainActor protocol WorkoutPhraseParsing { var isAvailable: Bool { get }; func parse(_ phrase: String) async throws -> WorkoutPhraseResult }`.
- `FitnessTimer/Services/FoundationModelsPhraseParser.swift` (new, iOS target only): `import FoundationModels`; a `@Generable` struct with `@Guide(description:)` on each field and `@Guide(.range(1...99))` on rounds; one `LanguageModelSession(instructions:)`; `respond(to:generating:)` with `GenerationOptions(sampling: .greedy)`; map the result to `WorkoutPhraseResult`. Exclude this file from `FitnessTimerWatch` with a synchronized-folder membership exception in `FitnessTimer.xcodeproj/project.pbxproj`.
- `FitnessTimer/Features/WorkoutSetupView.swift`: add the phrase field and a progress indicator while the session responds. Show nothing when `isAvailable` is false.
- `FitnessTimer/App/FitnessTimerApp.swift`: inject the parser. `FitnessTimer/Features/TimerPreviews.swift`: inject a fake that returns a fixed result.
- `FitnessTimer/Resources/Localizable.xcstrings`: the new strings with reviewed translations in all 11 languages.
- No entitlement. Spoken input would add `NSMicrophoneUsageDescription` and `NSSpeechRecognitionUsageDescription` to `Configuration/FitnessTimer-Info.plist`; this document does not recommend the spoken path.
- `FitnessTimerTests/WorkoutPhraseTests.swift` (new).

### Steps

1. RED: in `FitnessTimerTests/WorkoutPhraseTests.swift`, build `WorkoutPhraseResult(mode: .amrap, workSeconds: 1200, restSeconds: nil, rounds: nil)`. Assert `draft().configuration` equals `try WorkoutConfiguration(mode: .amrap, workSeconds: 1200)`. Assert that `workSeconds: 4000` for AMRAP is reported as out of range before it reaches the draft, because `WorkoutDraft.set(_:for:)` would silently clamp it to 3600.
2. GREEN: implement `WorkoutPhraseResult.draft()` with `WorkoutDraft.set(_:for:)`, after a `WorkoutField.range(for:)` check. Missing values keep the mode defaults.
3. RED: add a setup view-model test with a fake `WorkoutPhraseParsing`. Assert that a successful parse replaces the draft, that undo restores it, and that a thrown error sets the validation message.
4. GREEN: wire the parser call behind the protocol. The fake is the only parser in unit tests.
5. REFACTOR: keep the phrase error text next to the phrase field; the setup screen has no other error path.
6. Implement `FoundationModelsPhraseParser`. Switch on `availability`: for `.unavailable(.deviceNotEligible)` hide the feature; for `.modelNotReady` allow a retry. Turn generation errors for guardrail violation, unsupported language and exceeded context window into a user-facing error.
7. Commit after each green step.

Alternative to compare first: a rule-based parser in `FitnessTimer/Domain/` for a short list of phrases ("EMOM 12", "Tabata", "AMRAP 20"). It is deterministic, testable with unit tests, works on Apple Watch and in every language that the rules cover. SnapWOD's offline "device mode" suggests this covers the simple cases.

### Verification

- `Scripts/verify.sh`. Unit tests must pass with the fake only.
- Manual check on an Apple Intelligence device or a simulator on a host that supports Apple Intelligence: "every minute for 12 minutes" gives EMOM 1:00 × 12; "tabata" gives Intervals 0:20 / 0:10 × 8 or a validation message; nonsense gives the message and no crash.
- Profile with the Foundation Models Instruments template. Record the first-response latency.
- Set the device language to an unsupported one and confirm the field is hidden.
- The macOS `swift test` harness cannot load the framework. Record if no Apple Intelligence host is available.

## Research

### Platform availability

- iOS 26, iPadOS 26 and macOS 26, per Apple's newsroom. watchOS is not listed. The framework runs only when Apple Intelligence is on, on an eligible device.
- `SystemLanguageModel.default.availability` returns `.available` or `.unavailable(reason)`. Reported reasons are `deviceNotEligible`, `appleIntelligenceNotEnabled` and `modelNotReady`. Apple's reference page returned only a title through WebFetch; third-party write-ups and the WWDC25 session notes were used.
- `SystemLanguageModel.default.supportedLanguages` lists supported locales at run time. A developer forum thread reports that the model is unavailable when the device language is unsupported, for example Catalan.
- Context window: 4096 tokens shared between input and output, per an Apple forum answer. Not a limit for this feature.
- Guided generation uses constrained decoding. The output is structurally valid, but the values are not guaranteed to be sensible. Do not describe JSON in the prompt.
- iOS 27 (WWDC26 iOS guide): multimodal prompts with images and Vision tools, Dynamic Profiles that swap models, tools and instructions mid-session, the Evaluations framework for testing AI features beyond unit tests, and a Language Model protocol that accepts cloud models such as Claude and Gemini. Apps in the App Store Small Business Program with fewer than 2 million first-time downloads get Private Cloud Compute inference at no cloud API cost. A cloud model breaks the offline promise and is not needed here.

### Entitlements, capabilities and Info.plist keys

- None for on-device inference.
- Spoken input: `NSMicrophoneUsageDescription` and `NSSpeechRecognitionUsageDescription`.
- Private Cloud Compute: enrollment and configuration are described in Apple's "Adding server-side intelligence with Private Cloud Compute"; not verified here.

### App Review and policy notes

- No guideline targets on-device Foundation Models use. The output here is one mode and three numbers, so content-moderation guidelines do not apply in practice.
- Guideline 2.5.4 is not involved; there is no background mode.
- If a cloud provider is added later, guideline 5.1.1 data-collection disclosure applies. Not recommended.

### Open questions

- What share of users has Apple Intelligence on? Unknown; the app collects no analytics.
- Which of the app's 11 languages does the on-device model support? Check `supportedLanguages` on a device.
- Does `@Generable` on a type with `WorkoutMode` compile under Swift 6 strict concurrency without changes to `WorkoutMode`? Expected yes, because `@Generable` supports enums; verify in a spike.
- Would a rule-based parser cover most real phrases? Collect example phrases before choosing.

### Sources

- [Meet the Foundation Models framework, WWDC25 session 286 notes](https://wwdcnotes.com/documentation/wwdc25-286-meet-the-foundation-models-framework/)
- [Meet the Foundation Models framework, WWDC25 session 286 video](https://developer.apple.com/videos/play/wwdc2025/286/)
- [Generating Swift data structures with guided generation, Apple Developer Documentation](https://developer.apple.com/documentation/foundationmodels/generating-swift-data-structures-with-guided-generation) (title only through WebFetch)
- [SystemLanguageModel.Availability.UnavailableReason, Apple Developer Documentation](https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel/availability-swift.enum/unavailablereason) (title only through WebFetch)
- [HIG: Generative AI (Apple)](https://developer.apple.com/design/human-interface-guidelines/generative-ai)
- [WWDC26 iOS guide, Apple Developer](https://developer.apple.com/wwdc26/guides/ios/)
- [Apple Newsroom, Foundation Models framework unlocks new intelligent app experiences](https://www.apple.com/newsroom/2025/09/apples-foundation-models-framework-unlocks-new-intelligent-app-experiences/)
- [iClarified, Apple showcases new AI-powered apps built with Foundation Models framework](https://www.iclarified.com/98631/apple-showcases-new-aipowered-apps-built-with-foundation-models-framework)
- [Apple Developer Forums, WWDC25 Machine Learning and AI group lab summary](https://developer.apple.com/forums/thread/791086)
- [Apple Developer Forums, Foundation Models unavailable due to device language restriction](https://developer.apple.com/forums/thread/805378)
- [Create with Swift, Exploring the Foundation Models framework](https://createwithswift.com/exploring-the-foundation-models-framework/)
- [Build intelligent Siri experiences with App Schemas, WWDC26 session 240](https://developer.apple.com/videos/play/wwdc2026/240/)
- [SnapWOD (product page)](https://snapwod.github.io/snapwod)
- [RepCue: HIIT Workout Timer (App Store)](https://apps.apple.com/app/id6776945057)
