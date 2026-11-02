import Foundation

/// One App Store language that Scripts/store_screenshots.sh captures. The script sets
/// `TEST_RUNNER_STORE_LANGUAGE`; xcodebuild removes the prefix and gives `STORE_LANGUAGE` to the test runner.
struct StoreLanguage {
    let code: String
    let locale: String
    /// The app's phase names, so a capture waits for the designed phase in every language.
    let work: String
    let rest: String

    static let all = [StoreLanguage(code: "en", locale: "en_US", work: "Work", rest: "Rest"),
                      StoreLanguage(code: "es", locale: "es_ES", work: "Trabajo", rest: "Descanso"),
                      StoreLanguage(code: "de", locale: "de_DE", work: "Belastung", rest: "Erholung"),
                      StoreLanguage(code: "fr", locale: "fr_FR", work: "Effort", rest: "Repos"),
                      StoreLanguage(code: "it", locale: "it_IT", work: "Lavoro", rest: "Recupero"),
                      StoreLanguage(code: "pt-BR", locale: "pt_BR", work: "Esforço", rest: "Descanso"),
                      StoreLanguage(code: "ru", locale: "ru_RU", work: "Нагрузка", rest: "Отдых"),
                      StoreLanguage(code: "ja", locale: "ja_JP", work: "運動", rest: "休憩"),
                      StoreLanguage(code: "ko", locale: "ko_KR", work: "운동", rest: "휴식"),
                      StoreLanguage(code: "zh-Hans", locale: "zh_CN", work: "训练", rest: "休息"),
                      StoreLanguage(code: "zh-Hant", locale: "zh_TW", work: "訓練", rest: "休息")]

    /// The requested language, English when none is set, or nil for a code that is not in `all`.
    static var current: StoreLanguage? {
        let code = ProcessInfo.processInfo.environment["STORE_LANGUAGE"] ?? "en"
        return all.first { $0.code == code }
    }

    /// The App Store language with this code. A code that is not in `all` is a mistake in the test.
    static func named(_ code: String) -> StoreLanguage {
        guard let language = all.first(where: { $0.code == code }) else {
            preconditionFailure("\(code) is not an App Store language")
        }
        return language
    }

    /// The VoiceOver value of the clock, formatted as the app formats it.
    func spoken(seconds: Int) -> String {
        Duration.seconds(seconds)
            .formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide).locale(Locale(identifier: locale)))
    }
}
