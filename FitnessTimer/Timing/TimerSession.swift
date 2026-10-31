import Foundation
import Observation

nonisolated enum SessionStatus: Sendable {
    case ready
    case running
    case paused
    case completed
}

@MainActor
@Observable
final class TimerSession {
    private(set) var configuration = WorkoutConfiguration.defaults(for: .emom)
    private(set) var snapshot = TimerSnapshot.ready(configuration: .defaults(for: .emom))
    private(set) var status = SessionStatus.ready
    private(set) var countedRounds = 0
    private(set) var audioError: LocalizedStringResource?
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
    @ObservationIgnored private var updateTask: Task<Void, Never>?
    private var isForeground = true
    private var anchor: Duration?
    private var accumulated: Duration = .zero
    private var previousElapsed: Duration?
    private var restStartedAt: Duration?

    var isLocked: Bool {
        status == .running || status == .paused
    }

    var supportsHaptics: Bool {
        haptics.isAvailable
    }

    init(clock: any TimerClock, cues: any CuePlaying, haptics: any HapticPlaying,
         screen: any ScreenAwakeControlling, store: any WorkoutStore)
    {
        self.clock = clock
        self.cues = cues
        self.haptics = haptics
        self.screen = screen
        self.store = store
        isSoundEnabled = store.isSoundEnabled
        isHapticsEnabled = store.isHapticsEnabled
    }

    func start(_ configuration: WorkoutConfiguration) {
        guard !isLocked else { return }
        cancelUpdates()
        self.configuration = configuration
        accumulated = .zero
        previousElapsed = nil
        restStartedAt = nil
        countedRounds = 0
        audioError = nil
        anchor = clock.now
        status = .running
        reconcile(emitCues: isForeground)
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
        updateScreenAwake()
    }

    func resume() {
        guard status == .paused else { return }
        anchor = clock.now
        status = .running
        updateScreenAwake()
        beginUpdates()
    }

    func reset() {
        cancelUpdates()
        status = .ready
        anchor = nil
        accumulated = .zero
        previousElapsed = nil
        restStartedAt = nil
        countedRounds = 0
        audioError = nil
        snapshot = .ready(configuration: configuration)
        updateScreenAwake()
    }

    func refresh() {
        guard status == .running, isForeground else { return }
        reconcile(emitCues: true)
    }

    func setForeground(_ foreground: Bool) {
        isForeground = foreground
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

    private func reconcile(emitCues: Bool) {
        let currentElapsed = elapsed
        let engine = TimerEngine(configuration: configuration, restStartedAt: restStartedAt)
        let next = engine.snapshot(at: currentElapsed)
        let previous = previousElapsed == nil ? nil : snapshot
        let cue = engine.cue(from: previous, to: next)
        snapshot = next
        previousElapsed = currentElapsed
        if emitCues, isHapticsEnabled {
            if let cue {
                haptics.play(HapticFeedback(cue: cue))
            } else if next.remainingSeconds == 4, previous?.remainingSeconds != 4 {
                haptics.prepare()
            }
        }
        if emitCues, isSoundEnabled, let cue {
            do {
                try cues.play(cue)
                audioError = nil
            } catch {
                audioError = LocalizedStringResource("Sound unavailable. The visual timer is still running.",
                                                     bundle: .catalog)
            }
        }
        if snapshot.phase == .completed {
            status = .completed
            anchor = nil
            updateTask?.cancel()
            updateTask = nil
        }
        updateScreenAwake()
    }

    private func beginUpdates() {
        guard status == .running, isForeground else { return }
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
}
