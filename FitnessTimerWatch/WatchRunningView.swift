import SwiftUI

struct WatchRunningView: View {
    @Bindable var session: TimerSession
    let displayHeight: CGFloat

    private var snapshot: TimerSnapshot {
        session.snapshot
    }

    private var mode: WorkoutMode {
        session.configuration.mode
    }

    private var isInterval: Bool {
        mode == .intervals && snapshot.phase != .preparing
    }

    private var ink: Color {
        isInterval ? TimerTheme.background : TimerTheme.chalk
    }

    private var phase: String {
        session.status == .paused ? "Paused" : snapshot.phase.title
    }

    private var readout: TimerReadout {
        TimerReadout(snapshot: snapshot, configuration: session.configuration, status: session.status)
    }

    private var time: String {
        snapshot.phase == .preparing ? String(snapshot.remainingSeconds ?? 0) : readout.time
    }

    private var timeLabel: String {
        mode == .rest && snapshot.phase == .work ? "Work elapsed" : "Time remaining"
    }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                if !isInterval, !(mode == .rest && snapshot.phase == .work) {
                    Circle().stroke(TimerTheme.raised, lineWidth: 6)
                    Circle().trim(from: 0, to: snapshot.progress)
                        .stroke(TimerTheme.orange, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
                VStack(spacing: 1) {
                    Text(phase.uppercased()).font(TimerTheme.body(12, strong: true))
                        .accessibilityIdentifier("timer.phase").accessibilityValue(phase)
                    if let prompt = readout.countdownPrompt {
                        Text(prompt).font(TimerTheme.body(12, strong: true))
                            .accessibilityIdentifier("timer.countdown")
                    }
                    Text(time)
                        .font(TimerTheme.digits(displayHeight * 0.42, bold: true))
                        .lineLimit(1).minimumScaleFactor(0.5)
                        .accessibilityLabel(timeLabel)
                        .accessibilityValue(time)
                        .accessibilityIdentifier("timer.remaining")
                        .accessibilityAddTraits(.updatesFrequently)
                    if mode.hasRounds {
                        Text("Round \(snapshot.round) / \(session.configuration.rounds)")
                            .font(TimerTheme.body(14, strong: true))
                    }
                }
                .padding(8)
            }
            .frame(height: displayHeight)
            if mode == .amrap, snapshot.phase != .preparing {
                HStack {
                    Button(action: session.removeRound) { Image(systemName: "minus") }
                        .accessibilityLabel("Remove a round").accessibilityIdentifier("round.remove")
                        .disabled(session.countedRounds == 0)
                    Button("\(session.countedRounds) rounds +", action: session.addRound)
                        .accessibilityLabel("Add round").accessibilityValue(String(session.countedRounds))
                        .accessibilityIdentifier("round.add")
                }
            }
            if mode == .rest, snapshot.phase == .work {
                Button("Start Rest", action: session.startRest)
                    .buttonStyle(.borderedProminent)
                    .disabled(session.status != .running)
                    .accessibilityIdentifier("timer.startRest")
            }
            HStack {
                Button { session.isSoundEnabled.toggle() } label: {
                    Image(systemName: session.isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                }
                .accessibilityLabel(session.isSoundEnabled ? "Mute cues" : "Enable cues")
                .accessibilityIdentifier("sound.toggle")
                Button(action: session.reset) { Image(systemName: "arrow.counterclockwise") }
                    .accessibilityLabel("Reset").accessibilityIdentifier("timer.reset")
                Button {
                    if session.status == .paused {
                        session.resume()
                    } else {
                        session.pause()
                    }
                } label: {
                    Image(systemName: session.status == .paused ? "play.fill" : "pause.fill")
                        .frame(maxWidth: .infinity)
                }
                .accessibilityLabel(session.status == .paused ? "Resume" : "Pause")
                .accessibilityIdentifier(session.status == .paused ? "timer.resume" : "timer.pause")
            }
            if let error = session.audioError {
                Text(error).font(TimerTheme.body(12)).accessibilityIdentifier("sound.error")
            }
        }
        .foregroundStyle(ink)
        .padding(.vertical, 4)
        .background(isInterval ? (snapshot.phase == .rest ? TimerTheme.blue : TimerTheme.orange) : .clear,
                    in: RoundedRectangle(cornerRadius: 16))
    }
}
