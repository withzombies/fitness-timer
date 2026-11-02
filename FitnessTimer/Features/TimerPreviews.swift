#if DEBUG
import SwiftUI

/// Canvas fixtures use the real engine/session and silent, side-effect-free adapters.
@MainActor
private struct TimerPreviewScene: View {
    @State private var session: TimerSession
    @State private var library: WorkoutLibrary
    private let external: Bool

    init(mode: WorkoutMode = .emom, elapsed: Duration? = nil, paused: Bool = false, rounds: Int = 0,
         external: Bool = false)
    {
        self.external = external
        let clock = PreviewClock()
        let services = PreviewServices()
        let store = InMemoryWorkoutStore()
        let session = TimerSession(clock: clock, cues: services, haptics: services, screen: services, store: store)
        let library = WorkoutLibrary(store: store)
        library.select(mode)
        if let elapsed {
            session.start(.defaults(for: mode))
            clock.advance(by: elapsed)
            session.refresh()
            if mode == .rest {
                session.startRest()
            }
            for _ in 0 ..< rounds {
                session.addRound()
            }
            if paused {
                session.pause()
            }
        }
        _session = State(initialValue: session)
        _library = State(initialValue: library)
    }

    var body: some View {
        if external {
            ExternalTimerView(session: session)
        } else {
            TimerRootView(session: session, library: library,
                          accessPrompt: BackgroundAccessPrompt(access: NoBackgroundAccess()))
        }
    }
}

@MainActor
private final class PreviewClock: TimerClock {
    private let clock = ContinuousClock()
    private let origin = ContinuousClock.now
    private var offset = Duration.zero

    var now: Duration {
        offset + origin.duration(to: clock.now)
    }

    func advance(by duration: Duration) {
        offset += duration
    }

    func waitForNextUpdate() async throws {
        try await clock.sleep(for: .milliseconds(50))
    }
}

@MainActor
private final class PreviewServices: CuePlaying, HapticPlaying, ScreenAwakeControlling {
    let isAvailable = true
    func play(_: TimerCue) {}
    func stop() {}
    func prepare() {}
    func play(_: HapticFeedback) {}
    func setKeepAwake(_: Bool) {}
}

#Preview("Setup") {
    TimerPreviewScene()
}

#Preview("Three-second lead-in") {
    TimerPreviewScene(elapsed: .zero)
}

#Preview("EMOM running") {
    TimerPreviewScene(elapsed: .seconds(201))
}

#Preview("EMOM · next round countdown") {
    TimerDisplay(snapshot: TimerEngine(configuration: .defaults(for: .emom)).snapshot(at: .seconds(60)),
                 configuration: .defaults(for: .emom), status: .running, width: 340, height: 320)
        .padding(24)
        .background(TimerTheme.background)
}

#Preview("Intervals · rest starts in 3") {
    TimerDisplay(snapshot: TimerEngine(configuration: .defaults(for: .intervals)).snapshot(at: .seconds(30)),
                 configuration: .defaults(for: .intervals), status: .running, width: 340, height: 320)
        .padding(24)
        .background(TimerTheme.orange)
}

#Preview("Intervals · work starts in 3") {
    TimerDisplay(snapshot: TimerEngine(configuration: .defaults(for: .intervals)).snapshot(at: .seconds(60)),
                 configuration: .defaults(for: .intervals), status: .running, width: 340, height: 320)
        .padding(24)
        .background(TimerTheme.blue)
}

#Preview("AMRAP rounds") {
    TimerPreviewScene(mode: .amrap, elapsed: .seconds(159), rounds: 3)
}

#Preview("Rest countdown") {
    TimerPreviewScene(mode: .rest, elapsed: .seconds(29))
}

#Preview("Intervals · work") {
    TimerPreviewScene(mode: .intervals, elapsed: .seconds(135))
}

#Preview("Intervals · recovery") {
    TimerPreviewScene(mode: .intervals, elapsed: .seconds(156))
}

#Preview("Paused") {
    TimerPreviewScene(elapsed: .seconds(201), paused: true)
}

#Preview("Complete") {
    TimerPreviewScene(elapsed: .seconds(603))
}

#Preview("TV · ready", traits: .fixedLayout(width: 1920, height: 1080)) {
    TimerPreviewScene(external: true)
}

#Preview("TV · lead-in", traits: .fixedLayout(width: 1920, height: 1080)) {
    TimerPreviewScene(elapsed: .zero, external: true)
}

#Preview("TV · EMOM", traits: .fixedLayout(width: 1920, height: 1080)) {
    TimerPreviewScene(elapsed: .seconds(201), external: true)
}

#Preview("TV · Intervals recovery", traits: .fixedLayout(width: 1920, height: 1080)) {
    TimerPreviewScene(mode: .intervals, elapsed: .seconds(36), external: true)
}

#Preview("TV · AMRAP", traits: .fixedLayout(width: 1920, height: 1080)) {
    TimerPreviewScene(mode: .amrap, elapsed: .seconds(159), rounds: 7, external: true)
}

#Preview("TV · complete", traits: .fixedLayout(width: 1920, height: 1080)) {
    TimerPreviewScene(elapsed: .seconds(605), external: true)
}

#Preview("iPad landscape window", traits: .fixedLayout(width: 1194, height: 834)) {
    TimerPreviewScene(elapsed: .seconds(420))
}

#Preview("Duo wide window · AMRAP", traits: .fixedLayout(width: 848, height: 736)) {
    TimerPreviewScene(mode: .amrap, elapsed: .seconds(343), rounds: 6)
}

#Preview("Small phone window", traits: .fixedLayout(width: 320, height: 568)) {
    TimerPreviewScene()
}

#Preview("Phone landscape window", traits: .fixedLayout(width: 844, height: 390)) {
    TimerPreviewScene(elapsed: .seconds(201))
}

#Preview("iPad portrait window", traits: .fixedLayout(width: 834, height: 1194)) {
    TimerPreviewScene(mode: .amrap, elapsed: .seconds(159), rounds: 3)
}

#Preview("Presets") {
    let library = WorkoutLibrary(store: InMemoryWorkoutStore())
    try? library.savePreset("Tabata", .defaults(for: .intervals))
    try? library.savePreset("Heavy rest", .defaults(for: .rest))
    return PresetsView(library: library, current: .defaults(for: .emom), load: { _ in }, start: { _ in })
        .preferredColorScheme(.dark)
}

#Preview("Help and Privacy") {
    NavigationStack { AppInformationView() }.preferredColorScheme(.dark)
}

#Preview("Help and Privacy, Japanese") {
    NavigationStack { AppInformationView() }
        .preferredColorScheme(.dark)
        .environment(\.locale, Locale(identifier: "ja"))
}

#Preview("Accessibility text") {
    TimerPreviewScene().environment(\.dynamicTypeSize, .accessibility3)
}

private struct DurationWheelPreview: View {
    let field: WorkoutField
    @State private var draft: WorkoutDraft

    init(field: WorkoutField, mode: WorkoutMode, value: Int) {
        self.field = field
        var draft = WorkoutDraft(mode: mode)
        draft.set(value, for: field)
        _draft = State(initialValue: draft)
    }

    var body: some View {
        DurationWheel(field: field, draft: $draft).preferredColorScheme(.dark)
    }
}

#Preview("Duration wheel · Intervals work") {
    DurationWheelPreview(field: .work, mode: .intervals, value: 20)
}

#Preview("Duration wheel · AMRAP minutes only") {
    DurationWheelPreview(field: .work, mode: .amrap, value: 1200)
}

#Preview("Duration wheel · rounds") {
    DurationWheelPreview(field: .rounds, mode: .emom, value: 10)
}
#endif
