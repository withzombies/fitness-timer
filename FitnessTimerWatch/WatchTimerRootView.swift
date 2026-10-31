import AVFAudio
import SwiftUI

struct WatchTimerRootView: View {
    @Bindable var session: TimerSession
    let library: WorkoutLibrary
    @Environment(\.scenePhase) private var scenePhase

    /// The open mode is stored, so a relaunch returns to its setup screen.
    private var path: Binding<[WorkoutMode]> {
        Binding(get: { library.selectedMode.map { [$0] } ?? [] },
                set: { library.select($0.last) })
    }

    var body: some View {
        NavigationStack(path: path) {
            List {
                ForEach(WorkoutMode.allCases) { mode in
                    NavigationLink(value: mode) {
                        Label(mode.title, systemImage: mode.symbol)
                            .font(TimerTheme.body(18, strong: true))
                    }
                    .accessibilityIdentifier("mode.\(mode.rawValue)")
                }
                NavigationLink {
                    AppInformationView()
                } label: {
                    Label("Help and Privacy", systemImage: "info.circle")
                        .font(TimerTheme.body(14))
                }
                .accessibilityIdentifier("help.open")
            }
            .navigationTitle("Fitness Timer")
            .navigationDestination(for: WorkoutMode.self) { mode in
                WatchWorkoutView(mode: mode, session: session, library: library)
            }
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
    let library: WorkoutLibrary
    @State private var draft: WorkoutDraft

    init(mode: WorkoutMode, session: TimerSession, library: WorkoutLibrary) {
        self.mode = mode
        self.session = session
        self.library = library
        _draft = State(initialValue: WorkoutDraft(configuration: library.configuration(for: mode)))
    }

    var body: some View {
        Group {
            switch session.status {
            case .ready: setup
            case .completed: completion
            case .running, .paused: WatchRunningView(session: session)
            }
        }
        .navigationTitle(Text(mode.title))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(session.isLocked)
        .font(TimerTheme.body(16))
        .tint(TimerTheme.orange)
        .onChange(of: draft) { _, draft in
            if let configuration = try? draft.configuration() {
                library.remember(configuration)
            }
        }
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
                .accessibilityLabel(Text(field.title(for: mode)))
                .accessibilityValue(WatchFieldEditor.spokenValue(draft, field: field))
                .accessibilityIdentifier("edit.\(field.rawValue)")
            }

            Button("Start") {
                guard let configuration = try? draft.configuration() else { return }
                session.start(configuration)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("timer.start")
            .disabled(draft.validationMessage != nil)
            .handGestureShortcut(.primaryAction)
        }
    }

    private var completion: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text(LocalizedStringResource("finish.title", defaultValue: "Done",
                                             comment: "Big word shown when the whole workout has finished"))
                    .font(TimerTheme.digits(64, bold: true)).foregroundStyle(TimerTheme.orange)
                    .accessibilityIdentifier("timer.phase")
                    .accessibilityValue(String(localized: TimerPhase.completed.title))
                if mode == .amrap {
                    Text("\(session.countedRounds) rounds", comment: "A number of workout rounds")
                } else {
                    let seconds = session.configuration.totalSeconds ?? 0
                    Text("\(ClockText.compact(seconds: seconds)) complete")
                        .accessibilityLabel(Text("\(ClockText.spoken(seconds: seconds)) complete"))
                }
                Button("Go again") { session.start(session.configuration) }
                    .accessibilityIdentifier("timer.restart")
                Button("Edit workout", action: session.reset)
                    .accessibilityIdentifier("timer.reset")
                    .handGestureShortcut(.primaryAction)
            }
        }
    }
}
