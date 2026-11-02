import BackgroundTasks
import Foundation
import Synchronization

/// Experiment: keeps a timed workout running while the app is away with an iOS 26 continued-processing task. The
/// system shows its own card with the mode, the phase and the progress, and the person or the system can end the
/// run at any time.
///
/// The task handler runs on a background thread for the whole workout and copies the latest status from `Run` to
/// the system once a second. The main actor only writes that status, so no non-`Sendable` system object crosses.
@MainActor
final class ContinuedProcessingRunner: BackgroundRunning {
    /// `Configuration/FitnessTimer-Info.plist` permits `<prefix>.*`; each workout registers its own exact identifier.
    static let identifierPrefix = "dev.aquilon.fitnesstimer.workout"

    private var run: Run?
    private var onEnd: (@MainActor () -> Void)?

    var isRunning: Bool {
        run?.isRunning ?? false
    }

    func begin(_ status: BackgroundRunStatus, onEnd: @escaping @MainActor () -> Void) {
        end()
        let identifier = Self.identifierPrefix + "." + UUID().uuidString
        let run = Run(Self.display(status))
        guard
            BGTaskScheduler.shared.register(forTaskWithIdentifier: identifier, using: nil,
                                            launchHandler: Self.launchHandler(run, owner: self)) else { return }
        let request = BGContinuedProcessingTaskRequest(identifier: identifier, title: run.display.title,
                                                       subtitle: run.display.subtitle)
        // A run that cannot start now is useless for a workout that is already counting.
        request.strategy = .fail
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            return
        }
        self.run = run
        self.onEnd = onEnd
    }

    func update(_ status: BackgroundRunStatus) {
        run?.show(Self.display(status))
    }

    func end() {
        run?.finish()
        run = nil
        onEnd = nil
    }

    private func expired(_ ended: Run) {
        guard ended === run else { return }
        let onEnd = onEnd
        run = nil
        self.onEnd = nil
        onEnd?()
    }

    /// Title: the mode. Subtitle: "Round 1 of 5 · Rest" in EMOM and Intervals, otherwise the phase alone.
    private static func display(_ status: BackgroundRunStatus) -> Run.Display {
        let phase = String(localized: status.phase.title)
        let subtitle = status.round.map { round in
            let rounds = String(localized: LocalizedStringResource(
                "Round \(round) of \(status.totalRounds)", bundle: .catalog,
                comment: "The current round and the number of rounds"))
            return rounds + " · " + phase
        } ?? phase
        return Run.Display(title: String(localized: status.mode.title), subtitle: subtitle, fraction: status.fraction)
    }

    /// Built outside the main actor: the system calls it on a background queue.
    private nonisolated static func launchHandler(_ run: Run, owner: ContinuedProcessingRunner)
        -> @Sendable (BGTask) -> Void
    {
        { [weak owner] task in
            guard let task = task as? BGContinuedProcessingTask else {
                task.setTaskCompleted(success: false)
                return
            }
            if run.perform(task) {
                Task { @MainActor in owner?.expired(run) }
            }
        }
    }
}

/// One workout's background run, shared between the main actor and the task's thread.
private final nonisolated class Run: Sendable {
    struct Display: Equatable {
        let title: String
        let subtitle: String
        let fraction: Double
    }

    private struct State {
        var display: Display
        var isFinished = false
        var isExpired = false
    }

    private let state: Mutex<State>

    init(_ display: Display) {
        state = Mutex(State(display: display))
    }

    var display: Display {
        state.withLock { $0.display }
    }

    var isRunning: Bool {
        state.withLock { !$0.isFinished && !$0.isExpired }
    }

    func show(_ display: Display) {
        state.withLock { $0.display = display }
    }

    func finish() {
        state.withLock { $0.isFinished = true }
    }

    /// Reports progress until the workout ends or the system expires the task. Returns whether it expired.
    func perform(_ task: BGContinuedProcessingTask) -> Bool {
        task.expirationHandler = { [self] in
            state.withLock { $0.isExpired = true }
        }
        task.progress.totalUnitCount = 1000
        var shown: Display?
        while true {
            let current = state.withLock { $0 }
            if current.isFinished || current.isExpired {
                break
            }
            if current.display != shown {
                task.progress.completedUnitCount = Int64(current.display.fraction * 1000)
                task.updateTitle(current.display.title, subtitle: current.display.subtitle)
                shown = current.display
            }
            Thread.sleep(forTimeInterval: 1)
        }
        let expired = state.withLock { $0.isExpired }
        task.setTaskCompleted(success: !expired)
        return expired
    }
}
