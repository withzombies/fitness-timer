@testable import FitnessTimer
import Foundation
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

    @Test func rejectsZeroAndHugeValues() {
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

    @Test func rejectsValuesOutsideTheFieldLimits() {
        #expect(throws: ConfigurationError.outOfRange) {
            try WorkoutConfiguration(mode: .emom, workSeconds: 60, rounds: 100)
        }
        #expect(throws: ConfigurationError.outOfRange) {
            try WorkoutConfiguration(mode: .emom, workSeconds: 4, rounds: 10)
        }
    }

    @Test func intervalsOmitFinalRest() throws {
        let configuration = try WorkoutConfiguration(mode: .intervals, workSeconds: 20, restSeconds: 10, rounds: 3)
        #expect(configuration.totalSeconds == 80)
    }

    @Test(arguments: WorkoutMode.allCases)
    func encodingThenDecodingKeepsTheConfiguration(mode: WorkoutMode) throws {
        let configuration = WorkoutConfiguration.defaults(for: mode)
        let data = try JSONEncoder().encode(configuration)
        #expect(try JSONDecoder().decode(WorkoutConfiguration.self, from: data) == configuration)
    }

    static let unreachableConfigurations = [#"{"mode":"emom","workSeconds":0,"restSeconds":0,"rounds":10}"#,
                                            #"{"mode":"emom","workSeconds":4,"restSeconds":0,"rounds":10}"#,
                                            #"{"mode":"emom","workSeconds":60,"restSeconds":0,"rounds":100}"#,
                                            #"{"mode":"amrap","workSeconds":7200,"restSeconds":0,"rounds":1}"#,
                                            #"{"mode":"intervals","workSeconds":30,"restSeconds":0,"rounds":5}"#,
                                            #"{"mode":"rest","workSeconds":0,"restSeconds":4,"rounds":1}"#,
                                            #"{"mode":"sprint","workSeconds":30,"restSeconds":0,"rounds":1}"#,
                                            #"{"mode":"emom","workSeconds":60}"#]

    @Test(arguments: unreachableConfigurations)
    func decodingRejectsValuesTheSetupCannotProduce(json: String) {
        #expect(throws: (any Error).self) {
            try JSONDecoder().decode(WorkoutConfiguration.self, from: Data(json.utf8))
        }
    }

    @Test func decodingIgnoresFieldsTheModeDoesNotUse() throws {
        let json = #"{"mode":"amrap","workSeconds":120,"restSeconds":0,"rounds":1}"#
        let configuration = try JSONDecoder().decode(WorkoutConfiguration.self, from: Data(json.utf8))
        #expect(try configuration == WorkoutConfiguration(mode: .amrap, workSeconds: 120))
    }
}
