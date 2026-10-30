import AVFAudio
import SwiftUI

struct WatchTimerRootView: View {
    @Bindable var session: TimerSession
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            List(WorkoutMode.allCases) { mode in
                NavigationLink {
                    WatchWorkoutView(mode: mode, session: session)
                } label: {
                    Label(mode.title, systemImage: mode.symbol)
                        .font(TimerTheme.body(18, strong: true))
                }
                .accessibilityIdentifier("mode.\(mode.rawValue)")
            }
            .navigationTitle("Fitness Timer")
        }
        .tint(TimerTheme.orange)
        .onChange(of: scenePhase, initial: true) { _, phase in
            session.setForeground(phase == .active)
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { _ in
            session.stopAudio()
        }
    }
}

struct WatchWorkoutView: View {
    let mode: WorkoutMode
    @Bindable var session: TimerSession
    @State private var draft: WorkoutDraft

    init(mode: WorkoutMode, session: TimerSession) {
        self.mode = mode
        self.session = session
        _draft = State(initialValue: WorkoutDraft(mode: mode))
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 10) {
                    if session.status == .ready {
                        setup
                    } else if session.status == .completed {
                        completion
                    } else {
                        WatchRunningView(session: session,
                                         displayHeight: max(80, min(146, geometry.size.height
                                                 - (mode == .amrap || mode == .rest ? 116 : 68))))
                    }
                }
                .padding(.horizontal, 4)
            }
        }
        .navigationTitle(mode.title)
        .navigationBarBackButtonHidden(session.isLocked)
        .font(TimerTheme.body(16))
        .tint(TimerTheme.orange)
    }

    private var setup: some View {
        VStack(spacing: 10) {
            ForEach(draft.fields) { field in
                VStack(spacing: 2) {
                    Text(field.title(for: mode).uppercased())
                        .font(TimerTheme.body(12, strong: true))
                        .foregroundStyle(TimerTheme.secondary)
                    HStack(spacing: 4) {
                        adjustment(field, direction: -1)
                        Text(value(field)).font(TimerTheme.digits(32))
                            .lineLimit(1).minimumScaleFactor(0.6)
                            .frame(maxWidth: .infinity)
                            .accessibilityIdentifier("setup.\(field.rawValue)")
                        adjustment(field, direction: 1)
                    }
                }
            }
            Text(mode == .rest ? "Untimed work · timed rest · repeat" : "\(draft.summary) · \(total) total")
                .font(TimerTheme.body(13)).foregroundStyle(TimerTheme.secondary)
            Button("Start") {
                guard let configuration = try? draft.configuration() else { return }
                session.start(configuration)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("timer.start")
            .disabled(draft.validationMessage != nil)
        }
    }

    private var total: String {
        guard let configuration = try? draft.configuration() else { return "—" }
        return ClockText.compact(seconds: configuration.totalSeconds ?? 0)
    }

    private func value(_ field: WorkoutField) -> String {
        guard let number = Int(draft.text(for: field)) else { return "—" }
        return field == .rounds ? String(number) : ClockText.compact(seconds: number)
    }

    private func adjustment(_ field: WorkoutField, direction: Int) -> some View {
        let range = field.range(for: mode)
        let number = Int(draft.text(for: field)) ?? range.lowerBound
        return Button {
            draft.adjust(field, direction: direction)
        } label: {
            Image(systemName: direction > 0 ? "plus" : "minus").frame(width: 36, height: 36)
        }
        .buttonStyle(.plain)
        .background(TimerTheme.surface, in: RoundedRectangle(cornerRadius: 12))
        .disabled(direction > 0 ? number >= range.upperBound : number <= range.lowerBound)
        .accessibilityLabel("\(direction > 0 ? "Increase" : "Decrease") \(field.title(for: mode))")
        .accessibilityIdentifier("\(field.rawValue).\(direction > 0 ? "increase" : "decrease")")
    }

    private var completion: some View {
        VStack(spacing: 12) {
            Text("Done").font(TimerTheme.digits(64, bold: true)).foregroundStyle(TimerTheme.orange)
                .accessibilityIdentifier("timer.phase").accessibilityValue("Complete")
            if mode == .amrap {
                Text("\(session.countedRounds) rounds")
            }
            Button("Start again") { session.start(session.configuration) }
                .accessibilityIdentifier("timer.restart")
            Button("Setup", action: session.reset).accessibilityIdentifier("timer.reset")
        }
    }
}
