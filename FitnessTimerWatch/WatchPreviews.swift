#if DEBUG
import SwiftUI

@MainActor
private struct WatchPreviewScene: View {
    @State private var session: TimerSession
    @State private var library = WorkoutLibrary(store: InMemoryWorkoutStore())
    private let mode: WorkoutMode?

    init(mode: WorkoutMode? = nil, elapsed: Duration? = nil, paused: Bool = false) {
        self.mode = mode
        let clock = PreviewClock()
        let services = SilentPreviewServices()
        let session = TimerSession(
            clock: clock, cues: services, haptics: services, screen: services, store: InMemoryWorkoutStore())
        if let mode, let elapsed {
            session.start(.defaults(for: mode))
            clock.advance(by: elapsed)
            session.refresh()
            if mode == .rest {
                session.startRest()
            }
            if paused {
                session.pause()
            }
        }
        _session = State(initialValue: session)
    }

    var body: some View {
        if let mode {
            NavigationStack { WatchWorkoutView(mode: mode, session: session, library: library) }
        } else {
            WatchTimerRootView(session: session, library: library)
        }
    }
}

#Preview("Choose timer") { WatchPreviewScene() }
#Preview("Setup") { WatchPreviewScene(mode: .emom) }
#Preview("Prepare") { WatchPreviewScene(mode: .emom, elapsed: .zero) }
#Preview("EMOM") { WatchPreviewScene(mode: .emom, elapsed: .seconds(201)) }
#Preview("AMRAP") { WatchPreviewScene(mode: .amrap, elapsed: .seconds(30)) }
#Preview("Rest") { WatchPreviewScene(mode: .rest, elapsed: .seconds(30)) }
#Preview("Work") { WatchPreviewScene(mode: .intervals, elapsed: .seconds(10)) }
#Preview("Recovery") { WatchPreviewScene(mode: .intervals, elapsed: .seconds(40)) }
#Preview("Next interval") { WatchPreviewScene(mode: .intervals, elapsed: .seconds(30)) }
#Preview("Paused") { WatchPreviewScene(mode: .emom, elapsed: .seconds(30), paused: true) }
#Preview("Complete") { WatchPreviewScene(mode: .emom, elapsed: .seconds(603)) }
#Preview("Edit intervals") {
    @Previewable @State var draft = WorkoutDraft(mode: .intervals)
    NavigationStack { WatchFieldEditor(draft: $draft, field: .work) }
}

#Preview("Controls") {
    let services = SilentPreviewServices()
    NavigationStack {
        WatchControlsView(session: TimerSession(clock: PreviewClock(), cues: services, haptics: services,
                                                screen: services, store: InMemoryWorkoutStore()),
                          returnToTimer: {})
    }
}

#Preview("Help and Privacy") {
    NavigationStack { AppInformationView() }
}

#Preview("Accessibility") {
    WatchPreviewScene(mode: .emom).environment(\.dynamicTypeSize, .accessibility3)
}
#endif
