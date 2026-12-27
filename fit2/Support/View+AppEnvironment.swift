import SwiftUI

extension View {
    /// App-wide settings: the language and direction follow the app's language
    /// (Arabic is right-to-left with 1 2 3 digits), dark only, orange tint.
    /// Used by the app and by previews.
    func appEnvironment() -> some View {
        environment(\.locale, .app)
            .preferredColorScheme(.dark)
            .tint(Color.brand)
    }
}

extension Locale {
    /// True when the app is showing in Arabic. Arabic is the development language, so it is the fallback.
    static var appIsArabic: Bool {
        Bundle.main.preferredLocalizations.first?.hasPrefix("ar") ?? true
    }

    /// Arabic keeps 1 2 3 digits; any other language uses the device's own locale.
    static var app: Locale {
        appIsArabic ? Locale(identifier: "ar@numbers=latn") : .current
    }

    /// For the few places that show Arabic-Indic digits in Arabic, as in the design.
    static var appDigits: Locale {
        appIsArabic ? Locale(identifier: "ar") : .current
    }

    /// The language the voice coach speaks.
    static var appVoiceLanguage: String { appIsArabic ? "ar-SA" : "en-US" }
}
