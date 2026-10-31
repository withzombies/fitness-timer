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

    private var phaseTitle: LocalizedStringResource {
        session.status == .paused ? "Paused" : snapshot.phase.title
    }

    private var compact: Bool {
        availableSize.height < 650
    }

    private var spacing: CGFloat {
        compact ? 8 : 16
    }

    private var displayHeight: CGFloat {
        let wide = isWide && mode != .rest
        let controlHeight: CGFloat = compact ? 52 : 76
        let controls = wide && mode != .amrap ? 0
            : controlHeight * (mode == .rest && snapshot.phase == .work ? 2 : 1)
            + (mode == .rest && snapshot.phase == .work ? 12 : 0)
        let rounds: CGFloat = !wide && mode == .amrap ? (compact ? 100 : 164) : 0
        let rail: CGFloat = !wide && mode == .emom && configuration.rounds <= 20 ? (compact ? 12 : 28) : 0
        let gaps: CGFloat = 4 + (rounds > 0 ? 1 : 0) + (rail > 0 ? 1 : 0)
            + (session.isSoundEnabled ? 0 : 1) + (session.audioError == nil ? 0 : 1)
        let extras: CGFloat = (session.isSoundEnabled ? 0 : 36) + (session.audioError == nil ? 0 : 42)
        return max(56, availableSize.height - 64 - controls - rounds - rail
            - gaps * spacing - (compact ? 0 : 24) - extras)
    }

    var body: some View {
        Group {
            if isWide, mode != .rest {
                wideLayout
            } else {
                VStack(spacing: spacing) {
                    header
                    Spacer(minLength: compact ? 0 : 12)
                    display(width: availableSize.width)
                    if !session.isSoundEnabled {
                        mutedLabel
                    }
                    Spacer(minLength: compact ? 0 : 12)
                    if mode == .emom, configuration.rounds <= 20 {
                        RoundRail(rounds: configuration.rounds, current: snapshot.round, height: compact ? 12 : 28)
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
            VStack(spacing: spacing) {
                header
                Spacer(minLength: compact ? 0 : 12)
                display(width: availableSize.width * 0.64)
                if !session.isSoundEnabled {
                    mutedLabel
                }
                Spacer(minLength: compact ? 0 : 12)
                if mode == .amrap {
                    controls(width: availableSize.width * 0.64)
                }
                audioError
            }
            .frame(maxWidth: .infinity, minHeight: availableSize.height)
            VStack(spacing: spacing) {
                if mode == .amrap {
                    roundControls(large: true)
                } else {
                    RoundSchedule(configuration: configuration, snapshot: snapshot,
                                  height: max(80, availableSize.height - (compact ? 52 : 76) - spacing))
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
                headerCaption
                    .textCase(.uppercase)
                    .font(TimerTheme.body(14, strong: true))
                    .tracking(2)
                    .foregroundStyle(ink.opacity(0.7))
                headerSubtitle
                    .font(TimerTheme.body(24, strong: true))
                    .accessibilityIdentifier(
                        mode == .rest ? "timer.header" : mode == .intervals ? "timer.round" : "timer.phase")
                    .accessibilityValue(String(localized: phaseTitle))
            }
            Spacer(minLength: 0)
            CueButtons(session: session, ink: ink)
        }
    }

    private var headerCaption: Text {
        guard mode == .amrap else { return Text(mode.title) }
        let cap = configuration.totalSeconds ?? 0
        return Text("AMRAP · \(ClockText.compact(seconds: cap)) cap", comment: "AMRAP header with the time cap")
            .accessibilityLabel(Text("AMRAP · \(ClockText.spoken(seconds: cap)) cap", comment: "AMRAP header"))
    }

    private var headerSubtitle: Text {
        guard session.status != .paused else { return Text(phaseTitle) }
        switch mode {
        case .emom, .intervals: return Text("Round \(snapshot.round) of \(configuration.rounds)")
        case .rest: return Text(phaseTitle)
        case .amrap:
            let elapsed = max(0, (configuration.totalSeconds ?? 0) - (snapshot.workoutRemainingSeconds ?? 0))
            return Text("\(ClockText.compact(seconds: elapsed)) elapsed", comment: "AMRAP time since the start")
                .accessibilityLabel(Text("\(ClockText.spoken(seconds: elapsed)) elapsed", comment: "AMRAP time"))
        }
    }

    private func display(width: CGFloat) -> some View {
        TimerDisplay(snapshot: snapshot, configuration: configuration, status: session.status,
                     width: width, height: displayHeight)
    }

    private var mutedLabel: some View {
        Text("Sound muted")
            .accessibilityIdentifier("timer.muted")
            .font(TimerTheme.body(14, strong: true))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(ink.opacity(0.08), in: Capsule())
    }

    private func controls(width: CGFloat) -> some View {
        VStack(spacing: 12) {
            if mode == .rest, snapshot.phase == .work {
                Button("START REST", action: session.startRest)
                    .buttonStyle(WorkoutButtonStyle(fill: TimerTheme.orange, compact: compact))
                    .disabled(session.status != .running)
                    .accessibilityIdentifier("timer.startRest")
            }
            HStack(spacing: 12) {
                Button(action: session.reset) {
                    Image(systemName: "arrow.counterclockwise").font(.title2.weight(.semibold))
                }
                .buttonStyle(WorkoutButtonStyle(ink: ink, outlined: true, compact: compact))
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
                                                ink: mode == .intervals ? TimerTheme.chalk : TimerTheme.background,
                                                compact: compact))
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
        let fontSize: CGFloat = large ? min(190, availableSize.height * 0.25) : compact ? 40 : 80
        return Button(action: session.addRound) {
            VStack(spacing: compact ? 4 : large ? 24 : 4) {
                if large {
                    Text("ROUNDS").font(TimerTheme.body(14, strong: true)).tracking(2)
                        .foregroundStyle(TimerTheme.secondary)
                }
                Text(ClockText.count(session.countedRounds))
                    .font(TimerTheme.digits(fontSize, bold: true))
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .accessibilityIdentifier("round.count")
                Text(large ? "+" : "ROUNDS +")
                    .font(TimerTheme.body(14, strong: true))
                    .tracking(large ? 0 : 1)
                    .foregroundStyle(large ? TimerTheme.background : TimerTheme.secondary)
                    .padding(large ? 12 : 0)
                    .background(large ? TimerTheme.orange : .clear, in: Capsule())
            }
            .padding(compact ? 12 : 20)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .frame(minHeight: large ? max(80, availableSize.height - 100) : compact ? 80 : 150)
            .background(TimerTheme.surface, in: RoundedRectangle(cornerRadius: 28))
        }
        .buttonStyle(.plain)
        .foregroundStyle(TimerTheme.chalk)
        .accessibilityLabel("Add round")
        .accessibilityValue(session.countedRounds.formatted())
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
            .frame(minHeight: large ? 72 : compact ? 80 : 150)
            .overlay { RoundedRectangle(cornerRadius: 24).strokeBorder(TimerTheme.outline, lineWidth: 2) }
        }
        .buttonStyle(.plain)
        .disabled(session.countedRounds == 0)
        .opacity(session.countedRounds == 0 ? 0.4 : 1)
        .accessibilityLabel("Remove a round")
        .accessibilityIdentifier("round.remove")
    }

    @ViewBuilder private var audioError: some View {
        if let error = session.audioError {
            Label { Text(error) } icon: { Image(systemName: "speaker.slash") }
                .font(TimerTheme.body(14))
                .accessibilityIdentifier("sound.error")
        }
    }
}

private struct RoundRail: View {
    let rounds: Int
    let current: Int
    let height: CGFloat

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1 ... rounds, id: \.self) { round in
                RoundedRectangle(cornerRadius: 6)
                    .fill(round < current ? TimerTheme.chalk
                        : round == current ? TimerTheme.orange : TimerTheme.raised)
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}
