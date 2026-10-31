import SwiftUI

struct WatchControlsView: View {
    @Bindable var session: TimerSession
    let returnToTimer: () -> Void

    var body: some View {
        List {
            Button("Back to timer", action: returnToTimer)
                .accessibilityIdentifier("timer.show")

            Button {
                session.isSoundEnabled.toggle()
            } label: {
                session.isSoundEnabled ? Text("Mute sound") : Text("Enable sound")
            }
            .accessibilityIdentifier("sound.toggle")
            Button {
                session.isHapticsEnabled.toggle()
            } label: {
                session.isHapticsEnabled ? Text("Turn off haptics") : Text("Turn on haptics")
            }
            .accessibilityIdentifier("haptics.toggle")
            if session.configuration.mode == .amrap {
                Button("Remove a round", action: session.removeRound)
                    .disabled(session.countedRounds == 0)
                    .accessibilityIdentifier("round.remove")
            }
            Button("Reset", action: session.reset)
                .accessibilityIdentifier("timer.reset")
            if let error = session.audioError {
                Text(error).accessibilityIdentifier("sound.error")
            }
        }
        .accessibilityIdentifier("page.controls")
    }
}
