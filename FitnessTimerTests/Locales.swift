import Foundation

/// Fixed locales, so that text assertions do not depend on the language of the test machine.
let english = Locale(identifier: "en_US")
let spanish = Locale(identifier: "es_ES")
let german = Locale(identifier: "de_DE")
let french = Locale(identifier: "fr_FR")
let italian = Locale(identifier: "it_IT")
let brazilianPortuguese = Locale(identifier: "pt_BR")
let russian = Locale(identifier: "ru_RU")
let japanese = Locale(identifier: "ja_JP")
let korean = Locale(identifier: "ko_KR")
let simplifiedChinese = Locale(identifier: "zh-Hans_CN")
let traditionalChinese = Locale(identifier: "zh-Hant_TW")

/// Every translated language of the app, in the region its App Store listing targets first.
let translatedLocales = [spanish, german, french, italian, brazilianPortuguese,
                         russian, japanese, korean, simplifiedChinese, traditionalChinese]

extension LocalizedStringResource {
    /// The text that a view shows for this resource when the app runs in `locale`.
    func resolved(_ locale: Locale) -> String {
        var resource = self
        resource.locale = locale
        return String(localized: resource)
    }
}
