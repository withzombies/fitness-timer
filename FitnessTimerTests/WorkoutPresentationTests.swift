@testable import FitnessTimer
import Testing

struct WorkoutPresentationTests {
    @Test(arguments: WorkoutMode.allCases)
    func editableDraftStartsWithModeDefaults(mode: WorkoutMode) throws {
        let draft = WorkoutDraft(mode: mode)
        #expect(try draft.configuration() == .defaults(for: mode))
    }

    @Test func invalidDraftExplainsWhyItCannotStart() {
        var draft = WorkoutDraft(mode: .intervals)
        draft.restSecondsText = "0"
        #expect(draft.validationMessage != nil)
        #expect(throws: ConfigurationError.self) { try draft.configuration() }
        draft.restSecondsText = "10"
        #expect(draft.validationMessage == nil)
    }

    @Test func clockTextHandlesSecondsMinutesAndHours() {
        #expect(ClockText.compact(seconds: -1, locale: english) == "0:00")
        #expect(ClockText.compact(seconds: 59, locale: english) == "0:59")
        #expect(ClockText.compact(seconds: 60, locale: english) == "1:00")
        #expect(ClockText.compact(seconds: 3599, locale: english) == "59:59")
        #expect(ClockText.compact(seconds: 3600, locale: english) == "1:00:00")
        #expect(ClockText.compact(seconds: 86399, locale: english) == "23:59:59")
    }

    @Test(arguments: ["", "abc", "3.5", "0", "-1", "999999999999999999999999999999"])
    func invalidTextCannotReusePreviousDuration(text: String) {
        var draft = WorkoutDraft(mode: .rest)
        draft.restSecondsText = text
        #expect(draft.validationMessage != nil)
        #expect(throws: ConfigurationError.self) { try draft.configuration() }
    }

    @Test func stepperUsesModeSpecificStepsAndBounds() {
        var draft = WorkoutDraft(mode: .emom)
        draft.adjust(.work, direction: 1)
        #expect(draft.workSecondsText == "75")
        draft.workSecondsText = "15"
        draft.adjust(.work, direction: -1)
        #expect(draft.workSecondsText == "15")
        draft.roundsText = "99"
        draft.adjust(.rounds, direction: 1)
        #expect(draft.roundsText == "99")
        var intervals = WorkoutDraft(mode: .intervals)
        intervals.adjust(.rest, direction: -1)
        #expect(intervals.restSecondsText == "25")
    }

    @Test(arguments: WorkoutMode.allCases)
    func everyEditableFieldUsesItsStepAndClamps(mode: WorkoutMode) {
        var draft = WorkoutDraft(mode: mode)
        for field in draft.fields {
            let range = field.range(for: mode)
            let step = field.step(for: mode)
            draft.setText(String(range.lowerBound), for: field)
            draft.adjust(field, direction: -1)
            #expect(draft.text(for: field) == String(range.lowerBound))
            draft.adjust(field, direction: 1)
            #expect(draft.text(for: field) == String(range.lowerBound + step))
            draft.adjust(field, direction: -1)
            #expect(draft.text(for: field) == String(range.lowerBound))
            draft.setText(String(range.upperBound), for: field)
            draft.adjust(field, direction: 1)
            #expect(draft.text(for: field) == String(range.upperBound))
        }
    }

    @Test func summariesAndCompactClockMatchDesign() {
        #expect(WorkoutDraft(mode: .emom).summary(locale: english) == "10 × 1:00")
        #expect(WorkoutDraft(mode: .amrap).summary(locale: english) == "10:00")
        #expect(WorkoutDraft(mode: .intervals).summary(locale: english) == "0:30 / 0:30")
        #expect(ClockText.compact(seconds: 42, locale: english) == "0:42")
        #expect(ClockText.compact(seconds: 3600, locale: english) == "1:00:00")
    }

    @Test func savedConfigurationsSummarizeTheirActualValues() throws {
        #expect(try WorkoutConfiguration(mode: .emom, workSeconds: 15, rounds: 1).summary(locale: english)
            == "1 × 0:15")
        #expect(try WorkoutConfiguration(mode: .amrap, workSeconds: 120).summary(locale: english) == "2:00")
        #expect(try WorkoutConfiguration(mode: .rest, workSeconds: 0, restSeconds: 75).summary(locale: english)
            == "1:15")
        #expect(try WorkoutConfiguration(mode: .intervals, workSeconds: 45, restSeconds: 10, rounds: 3)
            .summary(locale: english) == "0:45 / 0:10")
    }

    @Test func editorEnforcesStepperBounds() {
        var draft = WorkoutDraft(mode: .amrap)
        draft.workSecondsText = "59"
        #expect(draft.validationMessage != nil)
        draft.workSecondsText = "3600"
        #expect(draft.validationMessage == nil)
    }

    @Test func draftFromConfigurationShowsItsValues() throws {
        let configuration = try WorkoutConfiguration(mode: .intervals, workSeconds: 45, restSeconds: 15, rounds: 8)
        let draft = WorkoutDraft(configuration: configuration)
        #expect(draft.mode == .intervals)
        #expect(draft.workSecondsText == "45")
        #expect(draft.restSecondsText == "15")
        #expect(draft.roundsText == "8")
        #expect(try draft.configuration() == configuration)
    }
}
