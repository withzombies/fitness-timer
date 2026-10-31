# iPhone haptic cues

Status: complete on 2026-10-31. Merged into `main`. Follow-ups are in `tasks.md` under Later.

Play a haptic on iPhone for each `TimerCue` that plays a sound: a light tap for `.countdown(n)`, a heavy tap for `.transition` and the system success pattern for `.completion`. Sound and haptics are two independent settings on iPhone and on the watch. Muting sound keeps haptics. Turning off haptics keeps sound.

Scope: haptics only. No spoken cues, no VoiceOver announcements, no persistence, no localization, no App Intents.

## Design

- `HapticFeedback` (Domain, pure, `Sendable`): `.lightImpact`, `.heavyImpact`, `.success`, made from a `TimerCue`.
- `HapticPlaying` (`@MainActor` protocol in `TimerDependencies.swift`): `isAvailable`, `prepare()`, `play(_:)`.
- `TimerSession` gets a separate `haptics` dependency and `isHapticsEnabled` (default true). Each cue goes to the haptic channel and to the sound channel, each behind its own setting. `CuePlaying` and `AudioCuePlayer` do not change.
- `TimerSession` prepares the haptic hardware one second before the 3-2-1 countdown and at start/resume.
- iOS adapter `HapticFeedbackPlayer`: `UIImpactFeedbackGenerator` (.light, .heavy) and `UINotificationFeedbackGenerator`. Hardware check: `CHHapticEngine.capabilitiesForHardware().supportsHaptics`.
- Watch adapter `WatchHapticPlayer`: `WKInterfaceDevice.play` with the same mapping as before (.click, .start, .success). `WatchCuePlayer` is deleted; the watch uses `AudioCuePlayer` for sound.
- UI: haptics button next to the sound button on iPhone (hidden when `isAvailable` is false) and a haptics row next to the sound row on the watch.

## Acceptance

- Unit tests: cue-to-haptic mapping, independent sound/haptics gating, prepare before the countdown, no haptics while background or paused.
- UI tests: toggle the haptics control on iPhone and on the watch.
- `Scripts/verify.sh` exits 0 on the assigned simulators.
- Physical-device haptic feel is not verified (simulators cannot play haptics).
