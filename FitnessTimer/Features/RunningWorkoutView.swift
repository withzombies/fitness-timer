import SwiftUI

struct RunningWorkoutView: View {
    @Bindable var session: TimerSession
    let availableSize: CGSize
    let isWide: Bool

    private var configuration: WorkoutConfiguration {
        session.configuration
    }

    private var snapshot: TimerSnapshot {
        session.snapshot
    }

    private var mode: WorkoutMode {
        configuration.mode
    }

    private var ink: Color {
        mode == .intervals ? TimerTheme.background : TimerTheme.chalk
    }

    private var phaseTitle: String {
        session.status == .paused ? "Paused" : snapshot.phase.title
    }

    var body: some View {
        Group {
            if isWide, mode != .rest {
                wideLayout
            } else {
                VStack(spacing: 16) {
                    header
                    Spacer(minLength: 20)
                    display(width: availableSize.width)
                    if !session.isSoundEnabled {
                        mutedLabel
                    }
                    Spacer(minLength: 20)
                    if mode == .emom, configuration.rounds <= 20 {
                        RoundRail(rounds: configuration.rounds, current: snapshot.round)
                    }
                    if mode == .amrap {
                        roundControls(large: false)
                    }
                    controls(width: availableSize.width)
                    audioError
                }
            }
        }
        .frame(minHeight: availableSize.height)
        .foregroundStyle(ink)
    }

    private var wideLayout: some View {
        HStack(alignment: .top, spacing: 24) {
            VStack(spacing: 20) {
                header
                Spacer(minLength: 20)
                display(width: availableSize.width * 0.64)
                if !session.isSoundEnabled {
                    mutedLabel
                }
                Spacer(minLength: 20)
                if mode == .amrap {
                    controls(width: availableSize.width * 0.64)
                }
                audioError
            }
            .frame(maxWidth: .infinity, minHeight: availableSize.height)
            VStack(spacing: 16) {
                if mode == .amrap {
                    roundControls(large: true)
                } else {
                    roundSchedule
                    controls(width: availableSize.width * 0.32)
                }
            }
            .frame(width: availableSize.width * 0.32)
            .frame(minHeight: availableSize.height)
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(headerCaption.uppercased())
                    .font(TimerTheme.body(14, strong: true))
                    .tracking(2)
                    .foregroundStyle(ink.opacity(0.7))
                Text(headerSubtitle)
                    .font(TimerTheme.body(24, strong: true))
                    .accessibilityIdentifier(
                        mode == .rest ? "timer.header" : mode == .intervals ? "timer.round" : "timer.phase")
                    .accessibilityValue(phaseTitle)
            }
            Spacer(minLength: 0)
            SoundButton(session: session, ink: ink)
        }
    }

    private var headerCaption: String {
        mode == .amrap ? "AMRAP · \(ClockText.compact(seconds: configuration.totalSeconds ?? 0)) cap" : mode.title
    }

    private var headerSubtitle: String {
        if session.status == .paused {
            return "Paused"
        }
        switch mode {
        case .emom, .intervals: return "Round \(snapshot.round) of \(configuration.rounds)"
        case .amrap:
            let elapsed = max(0, (configuration.totalSeconds ?? 0) - (snapshot.workoutRemainingSeconds ?? 0))
            return "\(ClockText.compact(seconds: elapsed)) elapsed"
        case .rest: return phaseTitle
        }
    }

    private func display(width: CGFloat) -> some View {
        TimerDisplay(snapshot: snapshot, configuration: configuration, status: session.status, width: width)
    }

    private var mutedLabel: some View {
        Text("Sound muted")
            .font(TimerTheme.body(14, strong: true))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(ink.opacity(0.08), in: Capsule())
    }

    private func controls(width: CGFloat) -> some View {
        VStack(spacing: 12) {
            if mode == .rest, snapshot.phase == .work {
                Button("START REST", action: session.startRest)
                    .buttonStyle(WorkoutButtonStyle(fill: TimerTheme.orange))
                    .disabled(session.status != .running)
                    .accessibilityIdentifier("timer.startRest")
            }
            HStack(spacing: 12) {
                Button(action: session.reset) {
                    Image(systemName: "arrow.counterclockwise").font(.title2.weight(.semibold))
                }
                .buttonStyle(WorkoutButtonStyle(ink: ink, outlined: true))
                .frame(width: max(64, width * 0.28))
                .accessibilityLabel("Reset")
                .accessibilityIdentifier("timer.reset")
                Button {
                    if session.status == .paused {
                        session.resume()
                    } else {
                        session.pause()
                    }
                } label: {
                    Label(session.status == .paused ? "RESUME" : "PAUSE",
                          systemImage: session.status == .paused ? "play.fill" : "pause.fill")
                        .tracking(2)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .buttonStyle(WorkoutButtonStyle(fill: ink,
                                                ink: mode == .intervals ? TimerTheme.chalk : TimerTheme.background))
                .accessibilityIdentifier(session.status == .paused ? "timer.resume" : "timer.pause")
            }
        }
    }

    @ViewBuilder
    private func roundControls(large: Bool) -> some View {
        if large {
            VStack(spacing: 12) {
                addRoundButton(large: true)
                removeRoundButton(large: true)
            }
        } else {
            HStack(spacing: 10) {
                removeRoundButton(large: false).frame(width: 76)
                addRoundButton(large: false)
            }
        }
    }

    private func addRoundButton(large: Bool) -> some View {
        Button(action: session.addRound) {
            VStack(spacing: large ? 24 : 4) {
                if large {
                    Text("ROUNDS").font(TimerTheme.body(14, strong: true)).tracking(2)
                        .foregroundStyle(TimerTheme.secondary)
                }
                Text(String(session.countedRounds))
                    .font(TimerTheme.digits(large ? 190 : 80, bold: true))
                    .accessibilityIdentifier("round.count")
                Text(large ? "+ Tap anywhere to add" : "ROUNDS · TAP TO ADD")
                    .font(TimerTheme.body(14, strong: true))
                    .tracking(large ? 0 : 1)
                    .foregroundStyle(large ? TimerTheme.background : TimerTheme.secondary)
                    .padding(large ? 12 : 0)
                    .background(large ? TimerTheme.orange : .clear, in: Capsule())
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .frame(minHeight: large ? max(360, availableSize.height - 100) : 150)
            .background(TimerTheme.surface, in: RoundedRectangle(cornerRadius: 28))
        }
        .buttonStyle(.plain)
        .foregroundStyle(TimerTheme.chalk)
        .accessibilityLabel("Add round")
        .accessibilityValue(String(session.countedRounds))
        .accessibilityIdentifier("round.add")
    }

    private func removeRoundButton(large: Bool) -> some View {
        Button(action: session.removeRound) {
            HStack {
                Image(systemName: "minus").font(.title2)
                if large {
                    Text("Remove a round").font(TimerTheme.body(18, strong: true))
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .frame(minHeight: large ? 72 : 150)
            .overlay { RoundedRectangle(cornerRadius: 24).strokeBorder(TimerTheme.outline, lineWidth: 2) }
        }
        .buttonStyle(.plain)
        .disabled(session.countedRounds == 0)
        .opacity(session.countedRounds == 0 ? 0.4 : 1)
        .accessibilityLabel("Remove a round")
        .accessibilityIdentifier("round.remove")
    }

    private var roundSchedule: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("ROUNDS").font(TimerTheme.body(14, strong: true)).tracking(2)
                .foregroundStyle(TimerTheme.secondary)
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(1 ... configuration.rounds, id: \.self) { round in
                        HStack {
                            Text("Round \(round)")
                            Spacer()
                            Text(scheduleValue(round))
                        }
                        .font(TimerTheme.body(18, strong: round == snapshot.round))
                        .padding(12)
                        .foregroundStyle(round == snapshot.round ? TimerTheme.background : TimerTheme.secondary)
                        .background(round == snapshot.round ? TimerTheme.orange : .clear,
                                    in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
        .padding(20)
        .frame(minHeight: max(360, availableSize.height - 100))
        .background(TimerTheme.surface, in: RoundedRectangle(cornerRadius: 28))
    }

    private func scheduleValue(_ round: Int) -> String {
        if round < snapshot.round {
            return "Done"
        }
        let seconds = round == snapshot.round ? (snapshot.remainingSeconds ?? 0) : configuration.workSeconds
        return ClockText.compact(seconds: seconds)
    }

    @ViewBuilder private var audioError: some View {
        if let error = session.audioError {
            Label(error, systemImage: "speaker.slash")
                .font(TimerTheme.body(14))
                .accessibilityIdentifier("sound.error")
        }
    }
}

private struct RoundRail: View {
    let rounds: Int
    let current: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1 ... rounds, id: \.self) { round in
                RoundedRectangle(cornerRadius: 6)
                    .fill(round < current ? TimerTheme.chalk
                        : round == current ? TimerTheme.orange : TimerTheme.raised)
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 28)
        .accessibilityHidden(true)
    }
}
