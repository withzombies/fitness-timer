@testable import FitnessTimer
import Testing

struct WorkoutConfigurationTests {
    @Test func defaultsMatchWorkoutFormats() {
        let emom = WorkoutConfiguration.defaults(for: .emom)
        #expect(emom.workSeconds == 60)
        #expect(emom.rounds == 10)
        #expect(emom.totalSeconds == 600)
        #expect(WorkoutConfiguration.defaults(for: .amrap).totalSeconds == 600)
        #expect(WorkoutConfiguration.defaults(for: .rest).totalSeconds == nil)
        #expect(WorkoutConfiguration.defaults(for: .intervals).totalSeconds == 270)
    }

    @Test func rejectsInvalidAndOverflowingConfigurations() {
        #expect(throws: ConfigurationError.self) {
            try WorkoutConfiguration(mode: .emom, workSeconds: 0, rounds: 1)
        }
        #expect(throws: ConfigurationError.self) {
            try WorkoutConfiguration(mode: .intervals, workSeconds: 30, restSeconds: 0, rounds: 1)
        }
        #expect(throws: ConfigurationError.self) {
            try WorkoutConfiguration(mode: .emom, workSeconds: 60, rounds: 0)
        }
        #expect(throws: ConfigurationError.self) {
            try WorkoutConfiguration(mode: .emom, workSeconds: Int.max, rounds: 2)
        }
    }

    @Test func intervalsOmitFinalRest() throws {
        let configuration = try WorkoutConfiguration(mode: .intervals, workSeconds: 20, restSeconds: 10, rounds: 3)
        #expect(configuration.totalSeconds == 80)
    }
}
