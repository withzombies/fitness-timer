import Foundation
import Observation

@MainActor
@Observable
final class TimerSession {
    private(set) var configuration = WorkoutConfiguration.defaults(for: .emom)
    private(set) var snapshot = TimerSnapshot.ready(configuration: .defaults(for: .emom))
    private(set) var status = SessionStatus.ready
    private(set) var countedRounds = 0
    var isSoundEnabled: Bool {
        didSet {
            store.isSoundEnabled = isSoundEnabled
            if !isSoundEnabled {
                cues.stop()
            }
        }
    }

    var isHapticsEnabled: Bool {
        didSet {
            store.isHapticsEnabled = isHapticsEnabled
        }
    }

    @ObservationIgnored private let clock: any TimerClock
    @ObservationIgnored private let cues: any CuePlaying
    @ObservationIgnored private let haptics: any HapticPlaying
    @ObservationIgnored private let screen: any ScreenAwakeControlling
    @ObservationIgnored private let store: any WorkoutStore
    @ObservationIgnored private let activity: any WorkoutActivityControlling
    @ObservationIgnored private let background: any BackgroundRunning
    @ObservationIgnored private var updateTask: Task<Void, Never>?
    private var isForeground = true
    private var anchor: Duration?
    private var accumulated: Duration = .zero
    private var reconciledSnapshot: TimerSnapshot?
    private var restStartedAt: Duration?
    /// What the Live Activity last showed, so a display refresh inside one phase does not update it.
    private var shownActivity: ShownActivity?

    var isLocked: Bool {
        status == .running || status == .paused
    }

    var supportsHaptics: Bool {
        haptics.isAvailable
    }

    init(clock: any TimerClock, cues: any CuePlaying, haptics: any HapticPlaying,
         screen: any ScreenAwakeControlling, store: any WorkoutStore,
         activity: any WorkoutActivityControlling = NoWorkoutActivity(),
         background: any BackgroundRunning = NoBackgroundRunning())
    {
        self.clock = clock
        self.cues = cues
        self.haptics = haptics
        self.screen = screen
        self.store = store
        self.activity = activity
        self.background = background
        isSoundEnabled = store.isSoundEnabled
        isHapticsEnabled = store.isHapticsEnabled
    }

    func start(_ configuration: WorkoutConfiguration) {
        guard !isLocked else { return }
        cancelUpdates()
        self.configuration = configuration
        clearProgress()
        anchor = clock.now
        status = .running
        reconcile(emitCues: isForeground)
        // Every running workout keeps going while the app is away.
        background.begin()
        beginUpdates()
    }

    func pause() {
        guard status == .running else { return }
        reconcile(emitCues: isForeground)
        guard status == .running else { return }
        accumulated = elapsed
        anchor = nil
        status = .paused
        cancelUpdates()
        background.end()
        updateScreenAwake()
        updateActivity()
    }

    func resume() {
        guard status == .paused else { return }
        anchor = clock.now
        status = .running
        updateScreenAwake()
        updateActivity()
        background.begin()
        beginUpdates()
    }

    func reset() {
        cancelUpdates()
        background.end()
        status = .ready
        anchor = nil
        clearProgress()
        snapshot = .ready(configuration: configuration)
        updateScreenAwake()
        updateActivity()
    }

    func refresh() {
        guard keepsUpdating else { return }
        reconcile(emitCues: true)
    }

    func setForeground(_ foreground: Bool) {
        isForeground = foreground
        if !foreground, status == .running, background.isRunning {
            // The background run keeps the update loop, the Live Activity and the sound going.
            updateScreenAwake()
            return
        }
        cancelUpdates()
        if foreground, status == .running {
            reconcile(emitCues: false)
            beginUpdates()
        }
        updateScreenAwake()
    }

    func addRound() {
        guard
            configuration.mode == .amrap, isLocked, snapshot.phase != .preparing,
            countedRounds < Int.max else { return }
        countedRounds += 1
    }

    func removeRound() {
        guard configuration.mode == .amrap, isLocked else { return }
        countedRounds = max(0, countedRounds - 1)
    }

    func startRest() {
        guard configuration.mode == .rest, status == .running else { return }
        reconcile(emitCues: isForeground)
        guard snapshot.phase == .work else { return }
        restStartedAt = elapsed
        reconcile(emitCues: isForeground)
    }

    func stopAudio() {
        cues.stop()
    }

    private var elapsed: Duration {
        accumulated + (anchor.map { max(.zero, clock.now - $0) } ?? .zero)
    }

    private var keepsUpdating: Bool {
        status == .running && (isForeground || background.isRunning)
    }

    private func clearProgress() {
        accumulated = .zero
        reconciledSnapshot = nil
        restStartedAt = nil
        countedRounds = 0
    }

    private func reconcile(emitCues: Bool) {
        let currentElapsed = elapsed
        let engine = TimerEngine(configuration: configuration, restStartedAt: restStartedAt)
        let next = engine.snapshot(at: currentElapsed)
        let previous = reconciledSnapshot
        let cue = engine.cue(from: previous, to: next)
        snapshot = next
        reconciledSnapshot = next
        // Haptic hardware works only in the foreground.
        if emitCues, isForeground, isHapticsEnabled {
            if let cue {
                haptics.play(HapticFeedback(cue: cue))
            } else if next.remainingSeconds == 4, previous?.remainingSeconds != 4 {
                haptics.prepare()
            }
        }
        // A cue the system refuses is skipped; the visual timer does not depend on it.
        if emitCues, isSoundEnabled, let cue {
            try? cues.play(cue)
        }
        if snapshot.phase == .completed {
            status = .completed
            accumulated = currentElapsed
            anchor = nil
            updateTask?.cancel()
            updateTask = nil
            background.end()
        }
        updateScreenAwake()
        updateActivity()
    }

    private func beginUpdates() {
        guard keepsUpdating else { return }
        let clock = clock
        updateTask = Task { [weak self] in
            while !Task.isCancelled {
                do {
                    try await clock.waitForNextUpdate()
                } catch {
                    return
                }
                guard !Task.isCancelled, let self else { return }
                refresh()
            }
        }
    }

    private func cancelUpdates() {
        updateTask?.cancel()
        updateTask = nil
        cues.stop()
    }

    private func updateScreenAwake() {
        screen.setKeepAwake(isForeground && status == .running)
    }

    private func updateActivity() {
        let progress = WorkoutProgress(configuration: configuration, restStartedAt: restStartedAt, elapsed: elapsed,
                                       isPaused: status == .paused)
        switch status {
        case .ready:
            guard let shown = shownActivity else { return }
            if shown != .finished {
                activity.remove()
            }
            shownActivity = nil
        case .completed:
            guard shownActivity != .finished else { return }
            activity.finish(progress)
            shownActivity = .finished
        case .running, .paused:
            let shown = ShownActivity.phase(snapshot.phaseIndex, snapshot.phase, isPaused: status == .paused,
                                            restStartedAt: restStartedAt)
            guard shown != shownActivity else { return }
            activity.show(progress)
            shownActivity = shown
        }
    }
}

private nonisolated enum ShownActivity: Equatable {
    case phase(Int, TimerPhase, isPaused: Bool, restStartedAt: Duration?)
    case finished
}
