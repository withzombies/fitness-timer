@testable import FitnessTimer
import Foundation
import Testing

struct WorkoutPresentationTests {
    @Test(arguments: WorkoutMode.allCases)
    func editableDraftStartsWithModeDefaults(mode: WorkoutMode) {
        let draft = WorkoutDraft(mode: mode)
        #expect(draft.configuration == .defaults(for: mode))
    }

    @Test(arguments: WorkoutMode.allCases)
    func draftConfigurationMatchesTheThrowingInitializerAtTheLimits(mode: WorkoutMode) throws {
        for bound in [\ClosedRange<Int>.lowerBound, \.upperBound] {
            var draft = WorkoutDraft(mode: mode)
            for field in mode.fields {
                draft.set(field.range(for: mode)[keyPath: bound], for: field)
            }
            let expected = try WorkoutConfiguration(mode: mode, workSeconds: draft.value(for: .work),
                                                    restSeconds: draft.value(for: .rest),
                                                    rounds: draft.value(for: .rounds))
            #expect(draft.configuration == expected)
        }
    }

    @Test func draftKeepsEverySecond() throws {
        // The wheels edit to the second, so a 0:20 EMOM stays 0:20.
        let typed = try WorkoutConfiguration(mode: .emom, workSeconds: 20, rounds: 99)
        let draft = WorkoutDraft(configuration: typed)
        #expect(draft.value(for: .work) == 20)
        #expect(draft.value(for: .rounds) == 99)
        #expect(draft.configuration == typed)
    }

    @Test func fieldTextShowsClockDigitsForTimesAndANumberForRounds() {
        let spanish = Locale(identifier: "es_ES")
        #expect(WorkoutField.work.text(75, locale: english) == "1:15")
        #expect(WorkoutField.rest.text(30, locale: english) == "0:30")
        #expect(WorkoutField.rounds.text(12, locale: english) == "12")
        #expect(WorkoutField.work.spokenText(75, locale: spanish) == ClockText.spoken(seconds: 75, locale: spanish))
        #expect(WorkoutField.rounds.spokenText(12, locale: english) == "12")
    }

    @Test func plusAndMinusStopAtTheFieldLimits() {
        var draft = WorkoutDraft(mode: .intervals)
        draft.set(5, for: .work)
        draft.set(99, for: .rounds)
        #expect(!draft.canAdjust(.work, direction: -1))
        #expect(draft.canAdjust(.work, direction: 1))
        #expect(!draft.canAdjust(.rounds, direction: 1))
        #expect(draft.canAdjust(.rounds, direction: -1))
    }

    @Test func clockTextHandlesSecondsMinutesAndHours() {
        #expect(ClockText.compact(seconds: -1, locale: english) == "0:00")
        #expect(ClockText.compact(seconds: 59, locale: english) == "0:59")
        #expect(ClockText.compact(seconds: 60, locale: english) == "1:00")
        #expect(ClockText.compact(seconds: 3599, locale: english) == "59:59")
        #expect(ClockText.compact(seconds: 3600, locale: english) == "1:00:00")
        #expect(ClockText.compact(seconds: 86399, locale: english) == "23:59:59")
    }

    @Test func secondWheelLabelsUseTwoLatinDigits() {
        #expect(ClockText.twoDigits(0, locale: english) == "00")
        #expect(ClockText.twoDigits(5, locale: english) == "05")
        #expect(ClockText.twoDigits(45, locale: english) == "45")
        #expect(ClockText.twoDigits(5, locale: Locale(identifier: "ar_EG")) == "05")
    }

    @Test func stepperUsesModeSpecificStepsAndBounds() {
        var draft = WorkoutDraft(mode: .emom)
        draft.adjust(.work, direction: 1)
        #expect(draft.value(for: .work) == 75)
        draft.set(15, for: .work)
        draft.adjust(.work, direction: -1)
        #expect(draft.value(for: .work) == 5)
        draft.adjust(.work, direction: -1)
        #expect(draft.value(for: .work) == 5)
        draft.set(99, for: .rounds)
        draft.adjust(.rounds, direction: 1)
        #expect(draft.value(for: .rounds) == 99)
        var intervals = WorkoutDraft(mode: .intervals)
        intervals.adjust(.rest, direction: -1)
        #expect(intervals.value(for: .rest) == 25)
    }

    @Test(arguments: WorkoutMode.allCases)
    func everyEditableFieldUsesItsStepAndClamps(mode: WorkoutMode) {
        var draft = WorkoutDraft(mode: mode)
        for field in draft.mode.fields {
            let range = field.range(for: mode)
            let step = field.step(for: mode)
            draft.set(range.lowerBound, for: field)
            draft.adjust(field, direction: -1)
            #expect(draft.value(for: field) == range.lowerBound)
            draft.adjust(field, direction: 1)
            #expect(draft.value(for: field) == field.stepped(range.lowerBound, direction: 1, for: mode))
            #expect(draft.value(for: field) % step == 0)
            draft.adjust(field, direction: -1)
            #expect(draft.value(for: field) == range.lowerBound)
            draft.set(range.upperBound, for: field)
            draft.adjust(field, direction: 1)
            #expect(draft.value(for: field) == range.upperBound)
        }
    }

    @Test func everyTimeFieldStartsAtFiveSeconds() {
        #expect(WorkoutField.rest.range(for: .rest) == 5 ... 900)
        #expect(WorkoutField.work.range(for: .emom) == 5 ... 600)
        #expect(WorkoutField.work.range(for: .amrap) == 5 ... 3600)
        #expect(WorkoutField.work.range(for: .intervals) == 5 ... 600)
        #expect(WorkoutField.rest.range(for: .intervals) == 5 ... 600)
    }

    @Test func minuteWheelsCoverEachFieldsLimits() {
        #expect(WorkoutField.work.minuteOptions(for: .emom) == 0 ... 10)
        #expect(WorkoutField.rest.minuteOptions(for: .rest) == 0 ... 15)
        #expect(WorkoutField.work.minuteOptions(for: .amrap) == 0 ... 60)
    }

    @Test func secondWheelsOfferOnlySecondsInsideTheLimits() {
        #expect(WorkoutField.rest.secondOptions(minute: 0, for: .rest) == 5 ... 59)
        #expect(WorkoutField.rest.secondOptions(minute: 1, for: .rest) == 0 ... 59)
        #expect(WorkoutField.rest.secondOptions(minute: 15, for: .rest) == 0 ... 0)
        #expect(WorkoutField.work.secondOptions(minute: 10, for: .emom) == 0 ... 0)
        #expect(WorkoutField.work.secondOptions(minute: 0, for: .amrap) == 5 ... 59)
        #expect(WorkoutField.work.secondOptions(minute: 60, for: .amrap) == 0 ... 0)
    }

    /// Whatever the wheels show is exactly what the draft stores: no choice is silently changed.
    @Test(arguments: WorkoutMode.allCases)
    func everyWheelChoiceIsStoredUnchanged(mode: WorkoutMode) {
        for field in mode.fields where field != .rounds {
            for minutes in field.minuteOptions(for: mode) {
                for seconds in field.secondOptions(minute: minutes, for: mode) {
                    #expect(field.range(for: mode).contains(minutes * 60 + seconds))
                    #expect(field.clamped(minutes * 60 + seconds, for: mode) == minutes * 60 + seconds)
                }
            }
        }
    }

    @Test func crownKeepsThePlusAndMinusGrid() {
        #expect(WorkoutField.rest.crownRange(for: .rest) == 0 ... 900)
        #expect(WorkoutField.work.crownRange(for: .amrap) == 0 ... 3600)
        #expect(WorkoutField.work.crownRange(for: .intervals) == 5 ... 600)
        #expect(WorkoutField.rounds.crownRange(for: .emom) == 1 ... 99)
    }

    @Test func plusAndMinusReachTheFiveSecondFloor() {
        #expect(WorkoutField.rest.stepped(5, direction: 1, for: .rest) == 15)
        #expect(WorkoutField.rest.stepped(15, direction: -1, for: .rest) == 5)
        #expect(WorkoutField.work.stepped(60, direction: -1, for: .amrap) == 5)
        #expect(WorkoutField.work.stepped(5, direction: 1, for: .amrap) == 60)
    }

    @Test func clampingKeepsEverySecondInsideTheLimits() {
        #expect(WorkoutField.work.clamped(0, for: .emom) == 5)
        #expect(WorkoutField.rest.clamped(4, for: .rest) == 5)
        #expect(WorkoutField.work.clamped(605, for: .intervals) == 600)
        #expect(WorkoutField.work.clamped(23, for: .intervals) == 23)
        #expect(WorkoutField.work.clamped(90, for: .amrap) == 90)
        #expect(WorkoutField.work.clamped(3601, for: .amrap) == 3600)
        #expect(WorkoutField.rounds.clamped(0, for: .emom) == 1)
        #expect(WorkoutField.rounds.clamped(100, for: .emom) == 99)
    }

    @Test func plusAndMinusMoveFromAnySecondToTheNextStep() {
        #expect(WorkoutField.work.stepped(23, direction: 1, for: .intervals) == 25)
        #expect(WorkoutField.work.stepped(23, direction: -1, for: .intervals) == 20)
        #expect(WorkoutField.work.stepped(25, direction: 1, for: .intervals) == 30)
        #expect(WorkoutField.work.stepped(25, direction: -1, for: .intervals) == 20)
        #expect(WorkoutField.work.stepped(90, direction: 1, for: .amrap) == 120)
        #expect(WorkoutField.work.stepped(90, direction: -1, for: .amrap) == 60)
        #expect(WorkoutField.work.stepped(20, direction: -1, for: .emom) == 15)
        #expect(WorkoutField.work.stepped(595, direction: 1, for: .intervals) == 600)
        #expect(WorkoutField.work.stepped(600, direction: 1, for: .intervals) == 600)
    }

    @Test func summariesAndCompactClockMatchDesign() {
        #expect(WorkoutDraft(mode: .emom).configuration.summary(locale: english) == "10 × 1:00")
        #expect(WorkoutDraft(mode: .amrap).configuration.summary(locale: english) == "10:00")
        #expect(WorkoutDraft(mode: .intervals).configuration.summary(locale: english) == "0:30 / 0:30")
    }

    @Test func captionPutsTheModeNameBeforeTheSummary() {
        #expect(WorkoutConfiguration.defaults(for: .emom).caption(locale: english) == "EMOM · 10 × 1:00")
        #expect(WorkoutConfiguration.defaults(for: .amrap).caption(locale: english) == "AMRAP · 10:00")
        #expect(WorkoutConfiguration.defaults(for: .rest).caption(locale: spanish) == "DESCANSO · 1:30")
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
        draft.set(4, for: .work)
        #expect(draft.value(for: .work) == 5)
        draft.set(7200, for: .work)
        #expect(draft.value(for: .work) == 3600)
        #expect(draft.configuration.workSeconds == 3600)
    }

    @Test func minuteAndSecondWheelsKeepTheOtherPartInsideTheLimits() {
        var rest = WorkoutDraft(mode: .rest)
        rest.set(63, for: .rest)
        rest.setMinutes(0, for: .rest)
        #expect(rest.value(for: .rest) == 5)

        var intervals = WorkoutDraft(mode: .intervals)
        intervals.set(60, for: .work)
        intervals.setSeconds(30, for: .work)
        #expect(intervals.value(for: .work) == 90)

        var amrap = WorkoutDraft(mode: .amrap)
        amrap.set(34, for: .work)
        amrap.setMinutes(60, for: .work)
        #expect(amrap.value(for: .work) == 3600)
    }

    @Test func draftFromConfigurationShowsItsValues() throws {
        let configuration = try WorkoutConfiguration(mode: .intervals, workSeconds: 45, restSeconds: 15, rounds: 8)
        let draft = WorkoutDraft(configuration: configuration)
        #expect(draft.mode == .intervals)
        #expect(draft.value(for: .work) == 45)
        #expect(draft.value(for: .rest) == 15)
        #expect(draft.value(for: .rounds) == 8)
        #expect(draft.configuration == configuration)
    }
}
