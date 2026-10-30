import SwiftUI

struct WatchControlsView: View {
    @Bindable var session: TimerSession
    let returnToTimer: () -> Void

    var body: some View {
        List {
            Button("Back to timer", action: returnToTimer)
                .accessibilityIdentifier("timer.show")

            Button(session.isSoundEnabled ? "Mute cues" : "Enable cues") {
                session.isSoundEnabled.toggle()
            }
            .accessibilityIdentifier("sound.toggle")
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
