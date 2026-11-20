import HealthKit
import os

/// Health access for the workout session that keeps a running workout and its Live Activity going while the phone is
/// locked. FIT TMR only asks to write workouts, which a session requires; it never saves one.
@MainActor
struct HealthWorkoutAccess: BackgroundAccess {
    private let health = HKHealthStore()

    var isUndecided: Bool {
        HKHealthStore.isHealthDataAvailable()
            && health.authorizationStatus(for: HKObjectType.workoutType()) == .notDetermined
    }

    func request() async {
        do {
            try await health.requestAuthorization(toShare: [HKObjectType.workoutType()], read: [])
        } catch {
            backgroundLog.error("Health authorization failed: \(String(describing: error), privacy: .public)")
        }
    }
}

/// Starts the HealthKit workout session that keeps the app and its Live Activity running in the background. It has no
/// workout builder, so nothing is collected or saved to Health. Synchronous HealthKit calls can wait on healthd;
/// isolate them from the UI actor so starting or ending a workout never stops timer updates or controls.
actor HealthWorkoutSession {
    private lazy var health = HKHealthStore()
    /// The session holds its delegate weakly. The returned end handler retains this actor and its delegate.
    /// HealthKit reports the end of a session after `end()` returns.
    private let delegate = WorkoutSessionLog()
    private var session: HKWorkoutSession?

    /// Starts a session and returns the handler that ends it, or nil when Health is unavailable, access is not
    /// granted, or the session fails to start.
    func start() async -> (@Sendable () async -> Void)? {
        guard HKHealthStore.isHealthDataAvailable() else {
            backgroundLog.notice("Health data unavailable; audio only")
            return nil
        }
        guard health.authorizationStatus(for: HKObjectType.workoutType()) == .sharingAuthorized else {
            backgroundLog.notice("Health access declined; audio only")
            return nil
        }
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .highIntensityIntervalTraining
        configuration.locationType = .indoor
        do {
            let session = try HKWorkoutSession(healthStore: health, configuration: configuration)
            session.delegate = delegate
            session.prepare()
            session.startActivity(with: .now)
            backgroundLog.notice("Workout session started")
            self.session = session
            return { await self.end() }
        } catch {
            backgroundLog.error("Workout session failed: \(String(describing: error), privacy: .public)")
            return nil
        }
    }

    private func end() {
        session?.end()
        session = nil
    }
}

/// Logs workout session state changes and failures; the session itself is managed by its actor.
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
