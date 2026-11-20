import os
import UIKit

/// Keeps a running workout going while the app is away.
///
/// iOS refuses Live Activity updates from an app that is only playing background media, so held audio alone
/// keeps the cues but freezes the card. An HealthKit workout session is a background reason that keeps both. The
/// session never has a workout builder, so nothing is collected or saved to Health: trainers run workouts they are
/// not doing themselves. The cue player still holds the audio session for the cues, and a short background task
/// covers the moment the app leaves the screen. Health access is decided once on the launch sheet; if it is declined
/// or unavailable, the held audio keeps the cues and the card falls back to its system clocks.
///
/// The `background` log category records each step (`log collect --device`, subsystem `dev.aquilon.fitnesstimer`).
@MainActor
final class WorkoutKeepAlive: BackgroundRunning {
    private let cues: any AudioHolding
    private let startWorkoutSession: @MainActor () async -> (@Sendable () async -> Void)?
    private var endWorkoutSession: (@Sendable () async -> Void)?
    private var sessionTask: Task<Void, Never>?
    private var generation = UUID()
    private var bridge = UIBackgroundTaskIdentifier.invalid
    private(set) var isRunning = false

    private var terminationObserver: (any NSObjectProtocol)?

    /// `startWorkoutSession` starts the background workout session and returns the handler that ends it, or nil
    /// when there is no session.
    init(cues: any AudioHolding, notifications: NotificationCenter = .default,
         startWorkoutSession: @escaping @MainActor () async -> (@Sendable () async -> Void)? = {
             await HealthWorkoutSession().start()
         })
    {
        self.cues = cues
        self.startWorkoutSession = startWorkoutSession
        // Swiping the app away during a workout ends the workout session and the held audio with the process.
        terminationObserver = notifications.addObserver(
            forName: UIApplication.willTerminateNotification, object: nil, queue: .main,
            using: { [weak self] _ in MainActor.assumeIsolated { self?.end() } })
    }

    func begin() {
        end()
        isRunning = true
        backgroundLog.notice("Keep-alive began")
        bridge = UIApplication.shared.beginBackgroundTask(withName: "Workout") { [weak self] in
            backgroundLog.notice("Background bridge expired")
            self?.endBridge()
        }
        cues.hold()
        let generation = generation
        // A reset must release a late session before a subsequent workout starts another one.
        let previous = sessionTask
        sessionTask = Task { [weak self] in
            await previous?.value
            guard let self, isRunning, self.generation == generation else { return }
            let endSession = await startWorkoutSession()
            guard isRunning, self.generation == generation else {
                await endSession?()
                return
            }
            endWorkoutSession = endSession
            if endSession != nil {
                // The session now keeps the app running; an open background task past 30 s risks termination.
                endBridge()
            }
        }
    }

    func end() {
        guard isRunning else { return }
        isRunning = false
        generation = UUID()
        cues.release()
        if let endSession = endWorkoutSession {
            let previous = sessionTask
            sessionTask = Task {
                await previous?.value
                await endSession()
            }
            endWorkoutSession = nil
        }
        endBridge()
        backgroundLog.notice("Keep-alive ended")
    }

    private func endBridge() {
        guard bridge != .invalid else { return }
        UIApplication.shared.endBackgroundTask(bridge)
        bridge = .invalid
        backgroundLog.notice("Background bridge ended")
    }
}
