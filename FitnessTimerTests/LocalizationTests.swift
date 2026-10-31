@testable import FitnessTimer
import Foundation
import Testing

struct LocalizationTests {
    @Test func modeNamesKeepAcronymsAndTranslateWords() {
        #expect(WorkoutMode.emom.title.resolved(spanish) == "EMOM")
        #expect(WorkoutMode.amrap.title.resolved(spanish) == "AMRAP")
        #expect(WorkoutMode.rest.title.resolved(spanish) == "DESCANSO")
        #expect(WorkoutMode.intervals.title.resolved(spanish) == "INTERVALOS")
        #expect(WorkoutMode.intervals.title.resolved(english) == "INTERVALS")
        #expect(WorkoutMode.amrap.subtitle.resolved(english) == "As many rounds as possible")
        #expect(WorkoutMode.amrap.subtitle.resolved(spanish) == "Tantas rondas como sea posible")
    }

    @Test(arguments: WorkoutMode.allCases)
    func everyModeSubtitleAndFieldHasSpanishText(mode: WorkoutMode) {
        #expect(mode.subtitle.resolved(spanish) != mode.subtitle.resolved(english))
        for field in mode.fields {
            #expect(field.title(for: mode).resolved(spanish) != field.title(for: mode).resolved(english))
        }
    }

    @Test(arguments: translatedLocales)
    func everyLanguageTranslatesModesFieldsPhasesAndPrompts(locale: Locale) {
        var resources: [LocalizedStringResource] = [TimerPhase.preparing.title, TimerPhase.work.title,
                                                    TimerPhase.rest.title, TimerPhase.completed.title,
                                                    WorkoutMode.rest.title, WorkoutMode.intervals.title]
        for mode in WorkoutMode.allCases {
            resources.append(mode.subtitle)
            resources += mode.fields.map { $0.title(for: mode) }
        }
        for resource in resources {
            #expect(resource.resolved(locale) != resource.resolved(english), "\(resource.key) in \(locale)")
        }
        #expect(WorkoutMode.emom.title.resolved(locale) == "EMOM")
        #expect(WorkoutMode.amrap.title.resolved(locale) == "AMRAP")
    }

    @Test(arguments: translatedLocales)
    func everyLanguageKeepsAsciiClockDigits(locale: Locale) {
        #expect(ClockText.compact(seconds: 75, locale: locale) == "1:15")
        #expect(WorkoutConfiguration.defaults(for: .emom).summary(locale: locale) == "10 × 1:00")
    }

    @Test func germanUsesPluralRoundsAndFoundationDurations() throws {
        let one = try WorkoutConfiguration(mode: .emom, workSeconds: 90, rounds: 1)
        #expect(one.spokenSummary.resolved(german) == "1 Runde zu je 1 Minute und 30 Sekunden")
        #expect(WorkoutConfiguration.defaults(for: .emom).spokenSummary.resolved(german) == "10 Runden zu je 1 Minute")
        #expect(WorkoutMode.intervals.title.resolved(german) == "INTERVALLE")
        #expect(ClockText.spoken(seconds: 3600, locale: german) == "1 Stunde")
    }

    @Test func frenchUsesPluralToursAndFoundationDurations() throws {
        let one = try WorkoutConfiguration(mode: .emom, workSeconds: 15, rounds: 1)
        // French puts a no-break space before a colon; CLDR puts one after the number of some units.
        #expect(one.spokenSummary.resolved(french) == "Intervalle de 15\u{00A0}secondes, 1 tour")
        #expect(WorkoutConfiguration.defaults(for: .emom).spokenSummary.resolved(french)
            == "Intervalle de 1 minute, 10 tours")
        var draft = WorkoutDraft(mode: .amrap)
        draft.workSecondsText = "59"
        #expect(draft.validationMessage?.resolved(french)
            == "Temps limite\u{00A0}: choisissez une valeur entre 1 minute et 1\u{00A0}heure.")
    }

    @Test func italianUsesInvariableRoundAndFoundationDurations() throws {
        let one = try WorkoutConfiguration(mode: .emom, workSeconds: 15, rounds: 1)
        #expect(one.spokenSummary.resolved(italian) == "Ogni 15 secondi per 1 round")
        #expect(WorkoutConfiguration.defaults(for: .emom).spokenSummary.resolved(italian)
            == "Ogni 1 minuto per 10 round")
        #expect(WorkoutMode.rest.title.resolved(italian) == "RECUPERO")
    }

    @Test func brazilianPortugueseUsesPluralRoundsAndFoundationDurations() throws {
        let one = try WorkoutConfiguration(mode: .emom, workSeconds: 15, rounds: 1)
        #expect(one.spokenSummary.resolved(brazilianPortuguese) == "A cada 15 segundos por 1 rodada")
        #expect(WorkoutConfiguration.defaults(for: .emom).spokenSummary.resolved(brazilianPortuguese)
            == "A cada 1 minuto por 10 rodadas")
        #expect(TimerPhase.preparing.title.resolved(brazilianPortuguese) == "Prepare-se")
    }

    /// Russian plural forms: 1 and 21 are "one", 2 to 4 and 22 are "few", 5 to 20 (with 11) are "many".
    @Test(arguments: [(1, "1 раунд"), (2, "2 раунда"), (4, "4 раунда"), (5, "5 раундов"), (11, "11 раундов"),
                      (21, "21 раунд"), (22, "22 раунда")])
    func russianRoundsUseEveryPluralForm(count: Int, expected: String) {
        #expect(LocalizedStringResource("\(count) rounds", bundle: .catalog).resolved(russian) == expected)
    }

    @Test func russianSummariesAvoidCaseEndingsOnDurations() {
        #expect(WorkoutConfiguration.defaults(for: .emom).spokenSummary.resolved(russian)
            == "Интервал 1 минута, 10 раундов")
        #expect(WorkoutConfiguration.defaults(for: .intervals).spokenSummary.resolved(russian)
            == "5 раундов: нагрузка 30 секунд, отдых 30 секунд")
        var rounds = WorkoutDraft(mode: .emom)
        rounds.roundsText = "100"
        #expect(rounds.validationMessage?.resolved(russian) == "Раунды: выберите значение от 1 до 99.")
        #expect(PresetNameError.tooLong.message.resolved(russian) == "Не более 30 символов.")
    }

    @Test func japaneseUsesCountersAndFoundationDurations() {
        #expect(WorkoutConfiguration.defaults(for: .emom).spokenSummary.resolved(japanese) == "1分ごと、10ラウンド")
        #expect(WorkoutConfiguration.defaults(for: .intervals).spokenSummary.resolved(japanese)
            == "5ラウンド、運動30秒・休憩30秒")
        #expect(ClockText.spoken(seconds: 90, locale: japanese) == "1分 30秒")
        #expect(PresetNameError.tooLong.message.resolved(japanese) == "30文字以内で入力してください。")
    }

    @Test func koreanUsesCountersAndFoundationDurations() {
        #expect(WorkoutConfiguration.defaults(for: .emom).spokenSummary.resolved(korean) == "1분마다, 10라운드")
        #expect(WorkoutConfiguration.defaults(for: .amrap).spokenSummary.resolved(korean) == "제한 시간 10분")
        #expect(TimerPhase.rest.title.resolved(korean) == "휴식")
    }

    @Test func simplifiedChineseUsesCountersAndFoundationDurations() {
        #expect(WorkoutConfiguration.defaults(for: .emom).spokenSummary.resolved(simplifiedChinese)
            == "每 1分钟，共 10 轮")
        #expect(WorkoutMode.intervals.title.resolved(simplifiedChinese) == "间歇")
    }

    @Test func traditionalChineseUsesCountersAndFoundationDurations() {
        #expect(WorkoutConfiguration.defaults(for: .emom).spokenSummary.resolved(traditionalChinese)
            == "每 1分鐘，共 10 回合")
        #expect(WorkoutMode.intervals.title.resolved(traditionalChinese) == "間歇")
    }

    @Test func phaseTitlesTranslate() {
        #expect(TimerPhase.preparing.title.resolved(spanish) == "Prepárate")
        #expect(TimerPhase.work.title.resolved(spanish) == "Trabajo")
        #expect(TimerPhase.rest.title.resolved(spanish) == "Descanso")
        #expect(TimerPhase.completed.title.resolved(spanish) == "Completado")
        #expect(TimerPhase.completed.title.resolved(english) == "Complete")
    }

    @Test func countdownPromptAndSpokenTimeFollowTheLocale() throws {
        let configuration = try WorkoutConfiguration(mode: .emom, workSeconds: 60, rounds: 2)
        let snapshot = TimerEngine(configuration: configuration).snapshot(at: .seconds(61))
        let readout = TimerReadout(snapshot: snapshot, configuration: configuration, status: .running,
                                   locale: spanish)
        #expect(readout.countdownPrompt?.resolved(spanish) == "Siguiente ronda en")
        #expect(readout.time == "2")
        #expect(readout.spokenTime == "2 segundos")
        let english = TimerReadout(snapshot: snapshot, configuration: configuration, status: .running,
                                   locale: english)
        #expect(english.spokenTime == "2 seconds")
    }

    @Test func clockReadoutSpeaksMinutesAndSeconds() {
        let configuration = WorkoutConfiguration.defaults(for: .amrap)
        let snapshot = TimerEngine(configuration: configuration).snapshot(at: .seconds(93))
        let readout = TimerReadout(snapshot: snapshot, configuration: configuration, status: .running,
                                   locale: spanish)
        #expect(readout.time == "8:30")
        #expect(readout.spokenTime == "8 minutos y 30 segundos")
    }

    @Test func clockDigitsStayPositionalAndAscii() {
        for locale in [english, spanish, Locale(identifier: "ar_EG")] {
            #expect(ClockText.compact(seconds: 75, locale: locale) == "1:15")
            #expect(ClockText.compact(seconds: 5, locale: locale) == "0:05")
            #expect(ClockText.compact(seconds: 3600, locale: locale) == "1:00:00")
        }
    }

    @Test func spokenDurationsReadNaturally() {
        #expect(ClockText.spoken(seconds: 90, locale: english) == "1 minute, 30 seconds")
        #expect(ClockText.spoken(seconds: 90, locale: spanish) == "1 minuto y 30 segundos")
        #expect(ClockText.spoken(seconds: 1, locale: spanish) == "1 segundo")
        #expect(ClockText.spoken(seconds: 3600, locale: spanish) == "1 hora")
    }

    @Test func summariesUsePluralRoundsAndSpokenDurations() throws {
        let one = try WorkoutConfiguration(mode: .emom, workSeconds: 15, rounds: 1)
        #expect(one.summary(locale: spanish) == "1 × 0:15")
        #expect(one.spokenSummary.resolved(english) == "Every 15 seconds for 1 round")
        #expect(one.spokenSummary.resolved(spanish) == "Cada 15 segundos durante 1 ronda")
        let ten = WorkoutConfiguration.defaults(for: .emom)
        #expect(ten.spokenSummary.resolved(spanish) == "Cada 1 minuto durante 10 rondas")
        let intervals = WorkoutConfiguration.defaults(for: .intervals)
        #expect(intervals.spokenSummary.resolved(spanish)
            == "5 rondas de 30 segundos de trabajo y 30 segundos de descanso")
    }

    @Test func validationMessagesTranslateAndFormatBounds() {
        var draft = WorkoutDraft(mode: .amrap)
        draft.workSecondsText = "59"
        #expect(draft.validationMessage?.resolved(english) == "Time cap must be between 1 minute and 1 hour.")
        #expect(draft.validationMessage?.resolved(spanish)
            == "Tiempo límite: elige un valor entre 1 minuto y 1 hora.")
        var rounds = WorkoutDraft(mode: .emom)
        rounds.roundsText = "100"
        #expect(rounds.validationMessage?.resolved(spanish) == "Rondas: elige un valor entre 1 y 99.")
        rounds.roundsText = ""
        #expect(rounds.validationMessage?.resolved(spanish) == "Indica al menos una ronda.")
    }

    @Test func presetNameProblemsTranslate() {
        #expect(PresetNameError.tooLong.message.resolved(english) == "Use 30 characters or fewer.")
        #expect(PresetNameError.tooLong.message.resolved(spanish) == "Usa 30 caracteres o menos.")
        #expect(PresetNameError.duplicate.message.resolved(spanish) == "Ya existe un preajuste con este nombre.")
    }
}
