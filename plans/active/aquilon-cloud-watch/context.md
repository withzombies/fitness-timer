# Context

Started from a clean checkout on main, initial implementation commits 93e0d8a and bf28bb8. The user supplied https://github.com/withzombies/fitness-timer.git and connected origin/pushed the baseline while implementation was in progress. Remote main matches bf28bb8; no force push is needed. Xcode 27.2 (27B48), Swift 6.4.2; downloaded and installed watchOS 27.2 runtime (24S116) for native testing.

The locally installed Developer ID certificate identifies Aquilon Security, LLC, team ZHKQWG3G6W. iOS certificate lookup also finds unrelated teams; do not substitute those. Connected GitHub profile is withzombies; the connector confirms repository admin/push access. Native Xcode and Safari automation now work. The user accepted the updated agreement and Cloud access is active. The first signed archive failed with No Accounts/missing profiles. User signed into Xcode after being asked; the retry succeeded and its signature verifies with team ZHKQWG3G6W.

## Research before implementation

Read complete comparable source files through the GitHub connector:
- https://github.com/altrhombus/FifteenTwo/blob/main/project.yml — single-target watchOS app, companion bundle relation and embedding.
- https://github.com/8b-is/qwave/blob/main/ci_scripts/ci_post_clone.sh — generate an ignored XcodeGen project after checkout.
- https://github.com/marvinvr/dusk-player/blob/main/ci_scripts/ci_post_clone.sh — fail-fast post-clone dependency preparation.

Current primary engineering guides reviewed:
- https://developer.apple.com/documentation/xcode/configuring-your-first-xcode-cloud-workflow — shared schemes, source access, team and app record onboarding.
- https://developer.apple.com/documentation/xcode/writing-custom-build-scripts — executable hooks, repository path, fail-fast semantics, per-action execution.
- https://developer.apple.com/documentation/watchos-apps/setting-up-a-watchos-project — watch app for existing iOS app.

User authorized implementation and provided the intended remote for Cloud, including pushing the reviewed changes. No extra plan approval checkpoint is needed. Cloud account/source authorization remains a one-time external step.

## Implementation and RED/GREEN evidence

- Added a single-target embedded watch app with an independent local session. Reuses Domain/Timing/TimerTheme/AudioCuePlayer and licensed resources directly; no extra framework, HealthKit, connectivity or extended runtime.
- Watched the new watch UI test fail against the empty scaffold: missing mode.emom button, `/tmp/fitnesstimer-watch-red-tests.log`.
- Watch UI tests then passed all four modes, AMRAP rounds and the 3/2/1 interval boundary. Added silent watch previews.
- Native watchOS 27 tests exposed AVAudioSession main-thread performance diagnostics. Async session activation alone was insufficient because AVAudioPlayer also activates hardware internally. Player construction/playback now belongs to a private actor; session calls use a separate actor and modern async activation where available. Ordered cancellable tasks stop stale playback and release pending activation after reset.
- RED: missing AudioSessionControlling/injected initializer (`/tmp/fitnesstimer-red-audio-async.log`). RED: construction reconfigured audio unexpectedly (`/tmp/fitnesstimer-audio-category-red-tests.log`). GREEN: both real-service tests plus AMRAP UI test passed with no runtime warnings (`/tmp/fitnesstimer-audio-worker-tests.log`). The preparation test now verifies that constructing a player leaves the existing category untouched; playback configures mixing on its worker.
- Added simulator selector platform regression tests. RED selected the iOS device named Watch; GREEN selects the watchOS runtime and preserves latest-iOS/default/error behavior. Three Python tests pass.
- A clean source checkout under `.build/cloud-checkout/` ran the actual Cloud post-clone hook successfully: regenerated project, formatting/lint, Python tests and 34 portable Swift tests. Both shared scheme files match regenerated output byte-for-byte. Log: `/tmp/fitnesstimer-fresh-cloud-bootstrap.log`.

Primary audio references: https://developer.apple.com/documentation/avfaudio/avaudiosession/activate(options:completionhandler:) and installed AVAudioSession headers. No performance checker or test was disabled.

## Final local verification

- `Scripts/verify.sh` completed with exit 0 on iPhone 17 Pro/iOS 26.5 and Apple Watch Series 12 (42mm)/watchOS 27.2. Both schemes build Debug and Release. Formatting and strict lint pass with zero compiler/linter/runtime warnings in the final log.
- iOS: 36 native unit methods in seven suites, six UI tests; watchOS: the same 36 unit methods and three watch UI tests. Portable harness: 34 methods; Python: three selector tests. Log: `/tmp/fitnesstimer-cloud-watch-final-verification.log`.
- Native results: `.build/Results/FitnessTimer-20261030T155413Z.xcresult` and `.build/Results/FitnessTimerWatch-20261030T155554Z.xcresult`. Inspected final watch captures in `.build/validation/watch-final-screens/`.
- Signed generic-device Release archive succeeded after the user signed in. Log: `/tmp/fitnesstimer-aquilon-signed-archive-retry.log`; archive: `.build/Archives/FitnessTimer.xcarchive`. `codesign --verify --deep --strict` passes. The iOS and embedded watch app both contain version 1.0.0/build 1, correct companion IDs, and Aquilon signatures. This is a development-signed archive, not an App Store submission/export.
- Re-ran XcodeGen after validation; shared schemes match fresh-checkout generation byte-for-byte and have matching build/test/archive target references. Xcode itself can rewrite scheme metadata while using a project; keep the generated version in the commit.
- Review against plan found no unsafe concurrency, skipped tests, extra runtime module, background/HealthKit claims or session-sync features. Required remote test/archive proof is tracked in watch-ui-redesign.

Cloud Build 2 succeeded on 8656b03 with a build-only action. Default now has required iOS/iPad/watch scheme Test actions and Archive without distribution, plus main/PR-to-main triggers. Full remote proof must use the redesigned watch commit; a build-only result is insufficient.

Cloud activation and verification completed during watch-ui-redesign. Default Build 5 on a7ca65c passed required iOS/watch Test actions and Archive. Both Cloud status checks are successful. Evidence and links are in watch-ui-redesign/context.md. No distribution post-action was added or run. Preserve these documents in place; no archive move is needed.
