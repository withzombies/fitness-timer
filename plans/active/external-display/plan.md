# AirPlay and external-display timer (iOS 27+)

Gyms want the running timer on the biggest screen in the room. On iOS 27 the app registers a SwiftUI scene accessory
(`sceneAccessory { ExternalNonInteractiveAccessory { ExternalTimerView } }`). When the phone mirrors to an Apple TV or
connects to a display by cable, the TV shows a full-screen, controls-free timer instead of a copy of the phone. The
phone keeps its full UI as the remote. An AirPlay picker sits with the cue buttons, and the setup screen explains that
Screen Mirroring starts the TV picture, because an app cannot start it.

Acceptance: the TV shows ready, lead-in, running, paused and completed stages for all four modes; beeps play on the
TV; the phone layouts, VoiceOver and translations stay correct; iOS 26 shows neither the hint nor a TV window.
