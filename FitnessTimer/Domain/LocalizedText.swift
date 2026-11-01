import Foundation

nonisolated extension LocalizedStringResource.BundleDescription {
    /// The bundle with the compiled `Localizable.xcstrings`: the app bundle, or the resource bundle of the
    /// Swift package that runs the domain tests on macOS.
    static var catalog: Self {
        #if SWIFT_PACKAGE
        .atURL(Bundle.module.bundleURL)
        #else
        .main
        #endif
    }
}

nonisolated extension FormatStyle where Self == Duration.UnitsFormatStyle {
    /// A duration in words, for VoiceOver and messages: "1 minute, 30 seconds" or "1 minuto y 30 segundos".
    static var spokenDuration: Self {
        .units(allowed: [.hours, .minutes, .seconds], width: .wide)
    }
}

nonisolated enum ClockText {
    /// Positional "m:ss" (and "h:mm:ss" from one hour) with the separator of `locale`. The digits stay ASCII
    /// in every locale because the Barlow clock font draws only Latin digits.
    static func compact(seconds: Int, locale: Locale = .autoupdatingCurrent) -> String {
        let seconds = max(0, seconds)
        let pattern: Duration.TimeFormatStyle.Pattern = seconds >= 3600 ? .hourMinuteSecond : .minuteSecond
        return Duration.seconds(seconds).formatted(.time(pattern: pattern).locale(digits(locale)))
    }

    /// The same duration in words, so VoiceOver does not read "1:30" as a ratio or a clock time.
    static func spoken(seconds: Int, locale: Locale = .autoupdatingCurrent) -> String {
        Duration.seconds(max(0, seconds)).formatted(.spokenDuration.locale(locale))
    }

    /// A count drawn with the clock font, such as the rounds in "10 × 1:00".
    static func count(_ value: Int, locale: Locale = .autoupdatingCurrent) -> String {
        value.formatted(.number.locale(digits(locale)))
    }

    /// The seconds of a minute in two clock digits, such as "05" on the second wheel.
    static func twoDigits(_ value: Int, locale: Locale = .autoupdatingCurrent) -> String {
        value.formatted(.number.precision(.integerLength(2)).grouping(.never).locale(digits(locale)))
    }

    private static func digits(_ locale: Locale) -> Locale {
        var components = Locale.Components(locale: locale)
        components.numberingSystem = "latn"
        return Locale(components: components)
    }
}
