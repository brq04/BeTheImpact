//
//  WatchTheme.swift  (watchOS)
//  Colors and Arabic text formatting shared by all watch screens.
//

import SwiftUI

enum WatchTheme {
    static let orange = Color(red: 1.0, green: 0.45, blue: 0.1)
    static let red = Color(red: 0.85, green: 0.12, blue: 0.05)
    static let card = Color(white: 0.17)
    static let track = Color(white: 0.25)
}

extension Locale {
    /// True when the watch shows Arabic. Arabic is the development language, so it is the fallback.
    static var appIsArabic: Bool { Bundle.main.preferredLocalizations.first?.hasPrefix("ar") ?? true }
}

/// Arabic-Indic digits (١٢٣) in Arabic; the watch's own digits in other languages.
func ar(_ n: Int) -> String {
    let locale = Locale.appIsArabic ? Locale(identifier: "ar@numbers=arab") : Locale.current
    return n.formatted(.number.locale(locale).grouping(.never))
}

/// "تصحيح واحد / تصحيحين / ٣ تصحيحات"
func correctionsLabel(_ n: Int) -> String {
    switch n {
    case 0: return String(localized: "بدون تصحيح")
    case 1: return String(localized: "تصحيح واحد بس")
    case 2: return String(localized: "تصحيحين بس")
    case 3...10: return String(localized: "\(ar(n)) تصحيحات")
    default: return String(localized: "\(ar(n)) تصحيح")
    }
}
