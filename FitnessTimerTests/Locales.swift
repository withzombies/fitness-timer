import Foundation

/// Fixed locales, so that text assertions do not depend on the language of the test machine.
let english = Locale(identifier: "en_US")
let spanish = Locale(identifier: "es_ES")

extension LocalizedStringResource {
    /// The text that a view shows for this resource when the app runs in `locale`.
    func resolved(_ locale: Locale) -> String {
        var resource = self
        resource.locale = locale
        return String(localized: resource)
    }
}
