import ActivityKit
import Foundation
import os
import UIKit

/// Shows the iPhone workout on the Lock Screen and in the Dynamic Island.
///
/// Each update goes to the system at once with the time it was made. ActivityKit ignores an update older than one it
/// has already shown, so a quick pause and resume cannot arrive in the wrong order, and an update the system is slow
/// to finish in the background cannot hold back the next phase (it did when updates waited for each other).
@MainActor
final class LiveActivityController: WorkoutActivityControlling {
    /// How long the completed card stays on the Lock Screen.
    static let summaryDuration: TimeInterval = 5 * 60

    /// `Activity` is not `Sendable`, so the main actor keeps only its identifier and each system call finds the
    /// activity again off the main actor.
    private var activityID: String?
    private var terminationObserver: (any NSObjectProtocol)?

    init() {
        // A card left by an earlier launch belongs to a workout this process does not have.
        let leftovers = Activity<WorkoutActivityAttributes>.activities.map(\.id)
        for id in leftovers {
            Task { await Self.end(id, content: nil, dismissalPolicy: .immediate, timestamp: .now) }
        }
        // Swiping the app away during a workout ends the process; without this the card stays on the Lock Screen
        // until the next launch. iOS sends the notification only to an app that is running, which a workout keeps.
        terminationObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.willTerminateNotification, object: nil, queue: .main,
            using: { _ in Self.endAllBeforeTermination() })
    }

    /// A terminating app has only moments, so this waits up to two seconds for the system to take the end.
    private nonisolated static func endAllBeforeTermination() {
        let ids = Activity<WorkoutActivityAttributes>.activities.map(\.id)
        guard !ids.isEmpty else { return }
        let ended = DispatchSemaphore(value: 0)
        Task.detached {
            for id in ids {
                await end(id, content: nil, dismissalPolicy: .immediate, timestamp: .now)
            }
            ended.signal()
        }
        let outcome = ended.wait(timeout: .now() + 2) == .success ? "yes" : "timed out"
        backgroundLog.notice("Cards ended before termination: \(outcome, privacy: .public)")
    }

    func show(_ progress: WorkoutProgress) {
        let now = Date.now
        let content = Self.content(progress, now: now)
        if let activityID {
            backgroundLog.info("Card update requested: \(content.state.phase.rawValue, privacy: .public)")
            Task { await Self.update(activityID, content: content, timestamp: now) }
        } else if ActivityAuthorizationInfo().areActivitiesEnabled {
            // The system refuses a request while the app is not in front or when the person turned these off;
            // the workout itself does not depend on the card.
            activityID = try? Activity.request(attributes: WorkoutActivityAttributes(), content: content).id
        }
    }

    func finish(_ progress: WorkoutProgress) {
        let now = Date.now
        end(Self.content(progress, now: now), dismissalPolicy: .after(now + Self.summaryDuration), timestamp: now)
    }

    func remove() {
        end(nil, dismissalPolicy: .immediate, timestamp: .now)
    }

    private func end(_ content: ActivityContent<WorkoutActivityState>?, dismissalPolicy: ActivityUIDismissalPolicy,
                     timestamp: Date)
    {
        guard let activityID else { return }
        self.activityID = nil
        Task { await Self.end(activityID, content: content, dismissalPolicy: dismissalPolicy, timestamp: timestamp) }
    }

    private static func content(_ progress: WorkoutProgress, now: Date) -> ActivityContent<WorkoutActivityState> {
        let state = WorkoutActivityState(progress: progress, now: now)
        return ActivityContent(state: state, staleDate: state.staleDate)
    }

    @concurrent
    private nonisolated static func update(_ id: String, content: ActivityContent<WorkoutActivityState>,
                                           timestamp: Date) async
    {
        await activity(id)?.update(content, alertConfiguration: nil, timestamp: timestamp)
        backgroundLog.info("Card update finished: \(content.state.phase.rawValue, privacy: .public)")
    }

    @concurrent
    private nonisolated static func end(_ id: String, content: ActivityContent<WorkoutActivityState>?,
                                        dismissalPolicy: ActivityUIDismissalPolicy, timestamp: Date) async
    {
        await activity(id)?.end(content, dismissalPolicy: dismissalPolicy, timestamp: timestamp)
    }

    private nonisolated static func activity(_ id: String) -> Activity<WorkoutActivityAttributes>? {
        Activity<WorkoutActivityAttributes>.activities.first { $0.id == id }
    }
}
