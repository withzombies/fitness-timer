import SwiftUI

struct RunningWorkoutView: View {
    let session: TimerSession
    let availableSize: CGSize
    let isWide: Bool
    @State private var headerHeight: CGFloat = 64

    private var configuration: WorkoutConfiguration {
        session.configuration
    }

    private var snapshot: TimerSnapshot {
        session.snapshot
    }

    private var mode: WorkoutMode {
        configuration.mode
    }

    private var tint: PhaseTint {
        PhaseTint(mode: mode, phase: snapshot.phase)
    }

    private var ink: Color {
        TimerTheme.ink(tint)
    }

    private var phaseTitle: LocalizedStringResource {
        snapshot.phase.title(isPaused: session.status == .paused)
    }

    private var layout: RunningLayout {
        RunningLayout(size: availableSize, isWide: isWide, headerHeight: headerHeight, configuration: configuration,
                      phase: snapshot.phase, isSoundEnabled: session.isSoundEnabled)
    }

    private var compact: Bool {
        layout.compact
    }

    var body: some View {
        let layout = layout
        return Group {
            if layout.isWide {
                wideLayout(layout)
            } else {
                VStack(spacing: layout.spacing) {
                    header
                    Spacer(minLength: layout.spacerLength)
                    display(layout)
                    if !session.isSoundEnabled {
                        mutedLabel
                    }
                    Spacer(minLength: layout.spacerLength)
                    if let railHeight = layout.railHeight {
                        RoundRail(rounds: configuration.rounds, current: snapshot.round, height: railHeight)
                    }
                    if mode == .amrap {
                        roundControls(large: false)
                    }
                    controls(width: layout.displayWidth)
                }
            }
        }
        .frame(minHeight: availableSize.height)
        .foregroundStyle(ink)
    }

    private func wideLayout(_ layout: RunningLayout) -> some View {
        HStack(alignment: .top, spacing: 24) {
            VStack(spacing: layout.spacing) {
                header
                Spacer(minLength: layout.spacerLength)
                display(layout)
                if !session.isSoundEnabled {
                    mutedLabel
                }
                Spacer(minLength: layout.spacerLength)
                if mode == .amrap {
                    controls(width: layout.displayWidth)
                }
            }
            .frame(maxWidth: .infinity, minHeight: availableSize.height)
            VStack(spacing: layout.spacing) {
                if mode == .amrap {
                    roundControls(large: true)
                } else {
                    RoundSchedule(configuration: configuration, snapshot: snapshot, height: layout.scheduleHeight)
                    controls(width: layout.sideWidth)
                }
            }
            .frame(width: layout.sideWidth)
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
                if let line = RoundSubtitle(configuration: configuration, snapshot: snapshot, status: session.status) {
                    Text(line.text)
                        .font(TimerTheme.body(24, strong: true))
                        .accessibilityLabel(Text(line.spoken))
                        .accessibilityIdentifier(mode == .intervals ? "timer.round" : "timer.phase")
                        .accessibilityValue(String(localized: phaseTitle))
                }
            }
            Spacer(minLength: 0)
            CueButtons(session: session, ink: ink)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { headerHeight = $0 }
    }

    private var headerCaption: Text {
        guard mode == .amrap else { return Text(mode.title) }
        let cap = configuration.totalSeconds ?? 0
        return Text("AMRAP · \(ClockText.compact(seconds: cap)) cap", comment: "AMRAP header with the time cap")
            .accessibilityLabel(Text("AMRAP · \(ClockText.spoken(seconds: cap)) cap", comment: "AMRAP header"))
    }

    private func display(_ layout: RunningLayout) -> some View {
        TimerDisplay(snapshot: snapshot, configuration: configuration, status: session.status,
                     width: layout.displayWidth, height: layout.displayHeight)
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
            if mode.isOpenWork(snapshot.phase) {
                Button("START REST", action: session.startRest)
                    .buttonStyle(WorkoutButtonStyle.filled(TimerTheme.orange, compact: compact))
                    .disabled(session.status != .running)
                    .accessibilityIdentifier("timer.startRest")
            }
            HStack(spacing: 12) {
                Button(action: session.reset) {
                    Image(systemName: "arrow.counterclockwise").font(.title2.weight(.semibold))
                }
                .buttonStyle(WorkoutButtonStyle.outlined(ink, compact: compact))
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
                .buttonStyle(WorkoutButtonStyle.filled(
                    ink,
                    ink: tint == .neutral ? TimerTheme.background : TimerTheme.chalk,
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
                if large {
                    Image(systemName: "plus")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(TimerTheme.orange)
                        .accessibilityHidden(true)
                } else {
                    Text("ROUNDS +")
                        .font(TimerTheme.body(14, strong: true))
                        .tracking(1)
                        .foregroundStyle(TimerTheme.secondary)
                }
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
