import ActivityKit

/// The workout Live Activity. Everything changes during a workout, so all of it is content state.
nonisolated struct WorkoutActivityAttributes: ActivityAttributes {
    typealias ContentState = WorkoutActivityState
}
