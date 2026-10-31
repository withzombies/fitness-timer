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

    private var phase: LocalizedStringResource {
        session.status == .paused ? "Paused" : snapshot.phase.title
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
            ViewThatFits(in: .vertical) {
                readout(size: geometry.size)
                ScrollView { readout(size: geometry.size) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .scenePadding(.horizontal)
    }

    private func readout(size: CGSize) -> some View {
        let readout = TimerReadout(snapshot: snapshot, configuration: session.configuration, status: session.status)
        let preparing = snapshot.phase == .preparing
        let time = preparing ? ClockText.count(snapshot.remainingSeconds ?? 0) : readout.time
        let spokenTime = preparing ? ClockText.spoken(seconds: snapshot.remainingSeconds ?? 0) : readout.spokenTime
        return VStack(spacing: 3) {
            Text(phase).textCase(.uppercase).font(TimerTheme.body(12, strong: true))
                .accessibilityIdentifier("timer.phase").accessibilityValue(String(localized: phase))
            Text(time)
                .font(TimerTheme.digits(min(80, size.width * 0.42,
                                            size.height * (preparing ? 0.6 : 0.32)), bold: true))
                .lineLimit(1).minimumScaleFactor(0.5)
                .foregroundStyle(preparing ? TimerTheme.orange : mode == .rest ? TimerTheme.blue : ink)
                .opacity(session.status == .paused ? 0.5 : 1)
                .accessibilityLabel(mode == .rest && snapshot.phase == .work
                    ? Text("Work elapsed") : Text("Time remaining"))
                .accessibilityIdentifier("timer.remaining")
                .accessibilityValue(spokenTime)
                .accessibilityAddTraits(.updatesFrequently)
            if let prompt = readout.countdownPrompt {
                Text(prompt).font(TimerTheme.body(12, strong: true))
                    .accessibilityIdentifier("timer.countdown")
            } else if mode.hasRounds, !preparing {
                Text("Round \(snapshot.round) / \(session.configuration.rounds)")
                    .font(TimerTheme.body(12, strong: true))
                    .accessibilityIdentifier("timer.round")
            }
            if !preparing, !(mode == .rest && snapshot.phase == .work) {
                progress
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var progress: some View {
        GeometryReader { track in
            ZStack(alignment: .leading) {
                Capsule().fill(ink.opacity(0.15))
                Capsule().fill(colored ? ink : TimerTheme.orange)
                    .frame(width: track.size.width * snapshot.progress)
            }
        }
        .frame(height: 4)
        .accessibilityElement()
        .accessibilityIdentifier("timer.progress")
        .accessibilityLabel("Interval progress")
        .accessibilityValue(snapshot.progress.formatted(.percent.precision(.fractionLength(0))))
    }

    /// The control Double Tap presses; none on the controls page, where it scrolls the list.
    private var primary: PrimaryAction? {
        PrimaryAction.resolve(status: session.status, mode: mode, phase: snapshot.phase, isControlsPage: page == 1)
    }

    private var actions: some View {
        HStack {
            if page == 0, snapshot.phase != .preparing {
                if mode == .amrap {
                    Button("\(session.countedRounds) rounds +", action: session.addRound)
                        .accessibilityLabel("Add round")
                        .accessibilityValue(session.countedRounds.formatted())
                        .accessibilityIdentifier("round.add")
                        .handGestureShortcut(.primaryAction, isEnabled: primary == .addRound)
                } else if mode == .rest, snapshot.phase == .work {
                    Button("Start Rest", action: session.startRest)
                        .disabled(session.status != .running)
                        .accessibilityIdentifier("timer.startRest")
                        .handGestureShortcut(.primaryAction, isEnabled: primary == .startRest)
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
            .accessibilityLabel(session.status == .paused ? Text("Resume") : Text("Pause"))
            .accessibilityIdentifier(session.status == .paused ? "timer.resume" : "timer.pause")
            .handGestureShortcut(.primaryAction, isEnabled: primary == .pause || primary == .resume)
        }
        .buttonStyle(.bordered)
        .tint(colored ? ink : TimerTheme.orange)
    }
}
