import AVFAudio
import HealthKit
import os
import UIKit

/// Keeps a running workout going while the app is away.
///
/// iOS refuses Live Activity updates from an app that is only playing background media, so held audio alone
/// keeps the cues but freezes the card. An HealthKit workout session is a background reason that keeps both. The
/// session never has a workout builder, so nothing is collected or saved to Health: trainers run workouts they are
/// not doing themselves. The cue player still holds the audio session for the cues, and a short background task
/// covers the permission prompt and the moment the app leaves the screen. If Health access is declined or
/// unavailable, the held audio keeps the cues and the card falls back to its system clocks.
///
/// The `background` log category records each step (`log collect --device`, subsystem `dev.aquilon.fitnesstimer`).
@MainActor
final class WorkoutKeepAlive: BackgroundRunning {
    private let cues: AudioCuePlayer
    private let health = HKHealthStore()
    private let delegate = WorkoutSessionLog()
    private var workout: HKWorkoutSession?
    private var bridge = UIBackgroundTaskIdentifier.invalid
    private var observers: [any NSObjectProtocol] = []
    /// Counts runs, so a permission answer that arrives after `end()` starts nothing.
    private var generation = 0
    private(set) var isRunning = false

    private var terminationObserver: (any NSObjectProtocol)?

    init(cues: AudioCuePlayer) {
        self.cues = cues
        // Swiping the app away during a workout ends the workout session and the held audio with the process.
        terminationObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.willTerminateNotification, object: nil, queue: .main,
            using: { [weak self] _ in MainActor.assumeIsolated { self?.end() } })
    }

    func begin() {
        end()
        isRunning = true
        generation += 1
        backgroundLog.notice("Keep-alive began")
        bridge = UIApplication.shared.beginBackgroundTask(withName: "Workout") { [weak self] in
            backgroundLog.notice("Background bridge expired")
            self?.endBridge()
        }
        cues.hold(true) { held in
            backgroundLog.notice("Audio hold \(held ? "on" : "failed", privacy: .public)")
        }
        let run = generation
        Task { await startWorkoutSession(run) }
        observe(AVAudioSession.interruptionNotification) { [weak self] notification in
            let type = (notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt)
                .flatMap(AVAudioSession.InterruptionType.init(rawValue:))
            backgroundLog.notice("Audio interruption \(type == .began ? "began" : "ended", privacy: .public)")
            guard type == .ended else { return }
            Task { @MainActor in self?.cues.resumeHold() }
        }
        observe(AVAudioSession.mediaServicesWereResetNotification) { [weak self] _ in
            backgroundLog.error("Media services were reset")
            Task { @MainActor in self?.cues.resumeHold() }
        }
    }

    func end() {
        guard isRunning else { return }
        isRunning = false
        generation += 1
        cues.hold(false)
        workout?.end()
        workout = nil
        for observer in observers {
            NotificationCenter.default.removeObserver(observer)
        }
        observers = []
        endBridge()
        backgroundLog.notice("Keep-alive ended")
    }

    private func startWorkoutSession(_ run: Int) async {
        guard HKHealthStore.isHealthDataAvailable() else {
            backgroundLog.notice("Health data unavailable; audio only")
            return
        }
        let workoutType = HKObjectType.workoutType()
        if health.authorizationStatus(for: workoutType) == .notDetermined {
            do {
                try await health.requestAuthorization(toShare: [workoutType], read: [])
            } catch {
                backgroundLog.error("Health authorization failed: \(String(describing: error), privacy: .public)")
            }
        }
        guard run == generation, isRunning else { return }
        guard health.authorizationStatus(for: workoutType) == .sharingAuthorized else {
            backgroundLog.notice("Health access declined; audio only")
            return
        }
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .highIntensityIntervalTraining
        configuration.locationType = .indoor
        do {
            let session = try HKWorkoutSession(healthStore: health, configuration: configuration)
            session.delegate = delegate
            session.prepare()
            session.startActivity(with: .now)
            workout = session
            backgroundLog.notice("Workout session started")
            // The session now keeps the app running; an open background task past 30 s risks termination.
            endBridge()
        } catch {
            backgroundLog.error("Workout session failed: \(String(describing: error), privacy: .public)")
        }
    }

    private func observe(_ name: Notification.Name, _ handler: @escaping @Sendable (Notification) -> Void) {
        observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil,
                                                                using: handler))
    }

    private func endBridge() {
        guard bridge != .invalid else { return }
        UIApplication.shared.endBackgroundTask(bridge)
        bridge = .invalid
        backgroundLog.notice("Background bridge ended")
    }
}

/// Logs workout session state changes and failures; the session itself is managed on the main actor.
private final nonisolated class WorkoutSessionLog: NSObject, HKWorkoutSessionDelegate {
    func workoutSession(_: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState,
                        from fromState: HKWorkoutSessionState, date _: Date)
    {
        backgroundLog.notice("Workout session state \(fromState.rawValue) -> \(toState.rawValue)")
    }

    func workoutSession(_: HKWorkoutSession, didFailWithError error: any Error) {
        backgroundLog.error("Workout session error: \(String(describing: error), privacy: .public)")
    }
}
