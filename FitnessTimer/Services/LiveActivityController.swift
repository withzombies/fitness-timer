import ActivityKit
import Foundation

/// Shows the iPhone workout on the Lock Screen and in the Dynamic Island. ActivityKit calls run in order on one
/// task chain, so a quick pause and resume cannot reach the system in the wrong order.
@MainActor
final class LiveActivityController: WorkoutActivityControlling {
    /// How long the completed card stays on the Lock Screen.
    static let summaryDuration: TimeInterval = 5 * 60

    /// `Activity` is not `Sendable`, so the main actor keeps only its identifier and each system call finds the
    /// activity again off the main actor.
    private var activityID: String?
    private var pending: Task<Void, Never>?

    init() {
        // A card left by an earlier launch belongs to a workout this process does not have.
        let leftovers = Activity<WorkoutActivityAttributes>.activities.map(\.id)
        for id in leftovers {
            enqueue { await Self.end(id, content: nil, dismissalPolicy: .immediate) }
        }
    }

    func show(_ progress: WorkoutProgress) {
        let content = Self.content(progress)
        if let activityID {
            enqueue { await Self.update(activityID, content: content) }
        } else if ActivityAuthorizationInfo().areActivitiesEnabled {
            // The system refuses a request while the app is not in front or when the person turned these off;
            // the workout itself does not depend on the card.
            activityID = try? Activity.request(attributes: WorkoutActivityAttributes(), content: content).id
        }
    }

    func finish(_ progress: WorkoutProgress) {
        end(Self.content(progress), dismissalPolicy: .after(.now + Self.summaryDuration))
    }

    func remove() {
        end(nil, dismissalPolicy: .immediate)
    }

    private func end(_ content: ActivityContent<WorkoutActivityState>?, dismissalPolicy: ActivityUIDismissalPolicy) {
        guard let activityID else { return }
        self.activityID = nil
        enqueue { await Self.end(activityID, content: content, dismissalPolicy: dismissalPolicy) }
    }

    private func enqueue(_ operation: @escaping @MainActor () async -> Void) {
        let previous = pending
        pending = Task {
            await previous?.value
            await operation()
        }
    }

    private static func content(_ progress: WorkoutProgress) -> ActivityContent<WorkoutActivityState> {
        let state = WorkoutActivityState(progress: progress, now: .now)
        return ActivityContent(state: state, staleDate: state.staleDate)
    }

    @concurrent
    private nonisolated static func update(_ id: String, content: ActivityContent<WorkoutActivityState>) async {
        await activity(id)?.update(content)
    }

    @concurrent
    private nonisolated static func end(_ id: String, content: ActivityContent<WorkoutActivityState>?,
                                        dismissalPolicy: ActivityUIDismissalPolicy) async
    {
        await activity(id)?.end(content, dismissalPolicy: dismissalPolicy)
    }

    private nonisolated static func activity(_ id: String) -> Activity<WorkoutActivityAttributes>? {
        Activity<WorkoutActivityAttributes>.activities.first { $0.id == id }
    }
}
