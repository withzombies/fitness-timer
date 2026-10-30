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
        Group {
            switch session.status {
            case .ready: setup
            case .completed: completion
            case .running, .paused: WatchRunningView(session: session)
            }
        }
        .navigationTitle(mode.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(session.isLocked)
        .font(TimerTheme.body(16))
        .tint(TimerTheme.orange)
    }

    private var setup: some View {
        VStack(spacing: 0) {
            List(draft.fields) { field in
                NavigationLink {
                    WatchFieldEditor(draft: $draft, field: field)
                } label: {
                    HStack {
                        Text(field.title(for: mode))
                        Spacer()
                        Text(WatchFieldEditor.value(draft, field: field))
                            .foregroundStyle(TimerTheme.secondary)
                    }
                }
                .accessibilityIdentifier("edit.\(field.rawValue)")
            }

            Button("Start") {
                guard let configuration = try? draft.configuration() else { return }
                session.start(configuration)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("timer.start")
            .disabled(draft.validationMessage != nil)
        }
    }

    private var completion: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text("Done").font(TimerTheme.digits(64, bold: true)).foregroundStyle(TimerTheme.orange)
                    .accessibilityIdentifier("timer.phase").accessibilityValue("Complete")
                if mode == .amrap {
                    Text("\(session.countedRounds) rounds")
                } else {
                    Text("\(ClockText.compact(seconds: session.configuration.totalSeconds ?? 0)) complete")
                }
                Button("Go again") { session.start(session.configuration) }
                    .accessibilityIdentifier("timer.restart")
                Button("Edit workout", action: session.reset).accessibilityIdentifier("timer.reset")
            }
        }
    }
}
