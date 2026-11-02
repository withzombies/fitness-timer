import HealthKit
import os

/// Health access for the workout session that keeps a running workout and its Live Activity going while the phone is
/// locked. FIT TMR only asks to write workouts, which a session requires; it never saves one.
@MainActor
struct HealthWorkoutAccess: BackgroundAccess {
    /// UI tests and screenshot runs pass this so the system prompt never covers the screen.
    static let skipArgument = "-skipBackgroundAccessPrompt"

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

/// The real Health access, unless a test or screenshot run asks to skip the prompt.
@MainActor
func makeBackgroundAccess(arguments: [String]) -> any BackgroundAccess {
    arguments.contains(HealthWorkoutAccess.skipArgument) ? NoBackgroundAccess() : HealthWorkoutAccess()
}
