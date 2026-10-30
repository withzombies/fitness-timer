import SwiftUI

struct WatchRunningView: View {
    @Bindable var session: TimerSession
    @State private var page = 0

    private var snapshot: TimerSnapshot {
        session.snapshot
    }

    private var mode: WorkoutMode {
        session.configuration.mode
    }

    private var colored: Bool {
        mode == .intervals && snapshot.phase != .preparing && page == 0
    }

    private var ink: Color {
        colored ? TimerTheme.background : TimerTheme.chalk
    }

    private var phase: String {
        session.status == .paused ? "Paused" : snapshot.phase == .preparing ? "Get ready" : snapshot.phase.title
    }

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                timer.tag(0)
                WatchControlsView(session: session, returnToTimer: { page = 0 }).tag(1)
            }
            .tabViewStyle(.verticalPage)
            .frame(maxHeight: .infinity)
            actions
        }
        .toolbar {
            if page == 0 {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Controls", systemImage: "slider.horizontal.3") { page = 1 }
                        .accessibilityIdentifier("timer.controls")
                }
            }
        }
        .foregroundStyle(ink)
        .containerBackground(colored
            ? (snapshot.phase == .rest ? TimerTheme.blue : TimerTheme.orange)
            : TimerTheme.background, for: .navigation)
    }

    private var timer: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 4) {
                    Text(phase.uppercased()).font(TimerTheme.body(12, strong: true))
                        .accessibilityIdentifier("timer.phase").accessibilityValue(phase)
                    let readout = TimerReadout(snapshot: snapshot, configuration: session.configuration,
                                               status: session.status)
                    if let prompt = readout.countdownPrompt {
                        Text(prompt).font(TimerTheme.body(12, strong: true))
                            .accessibilityIdentifier("timer.countdown")
                    }
                    Text(snapshot.phase == .preparing ? String(snapshot.remainingSeconds ?? 0) : readout.time)
                        .font(TimerTheme.digits(
                            min(80, geometry.size.width * 0.42, geometry.size.height * 0.48), bold: true))
                        .lineLimit(1).minimumScaleFactor(0.5)
                        .opacity(session.status == .paused ? 0.5 : 1)
                        .accessibilityLabel(mode == .rest && snapshot.phase == .work
                            ? "Work elapsed" : "Time remaining")
                        .accessibilityIdentifier("timer.remaining")
                        .accessibilityValue(snapshot.phase == .preparing
                            ? String(snapshot.remainingSeconds ?? 0) : readout.time)
                        .accessibilityAddTraits(.updatesFrequently)
                    if mode.hasRounds {
                        Text("Round \(snapshot.round) / \(session.configuration.rounds)")
                            .font(TimerTheme.body(12, strong: true))
                    }
                    if !(mode == .rest && snapshot.phase == .work) {
                        ProgressView(value: snapshot.progress)
                            .tint(colored ? ink : TimerTheme.orange)
                            .accessibilityLabel("Interval progress")
                    }
                }
                .frame(maxWidth: .infinity, minHeight: geometry.size.height)
            }
        }
        .scenePadding(.horizontal)
        .accessibilityIdentifier("page.timer")
    }

    private var actions: some View {
        HStack {
            if page == 0, snapshot.phase != .preparing {
                if mode == .amrap {
                    Button("\(session.countedRounds) rounds +", action: session.addRound)
                        .accessibilityLabel("Add round")
                        .accessibilityValue(String(session.countedRounds))
                        .accessibilityIdentifier("round.add")
                } else if mode == .rest, snapshot.phase == .work {
                    Button("Start Rest", action: session.startRest)
                        .disabled(session.status != .running)
                        .accessibilityIdentifier("timer.startRest")
                }
            }
            Button {
                if session.status == .paused {
                    session.resume()
                } else {
                    session.pause()
                }
            } label: {
                Image(systemName: session.status == .paused ? "play.fill" : "pause.fill")
                    .frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel(session.status == .paused ? "Resume" : "Pause")
            .accessibilityIdentifier(session.status == .paused ? "timer.resume" : "timer.pause")
        }
        .buttonStyle(.bordered)
        .tint(colored ? ink : TimerTheme.orange)
    }
}
