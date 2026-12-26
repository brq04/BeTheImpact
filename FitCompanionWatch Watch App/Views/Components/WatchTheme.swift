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

/// Arabic-Indic digits (١٢٣)
func ar(_ n: Int) -> String {
    n.formatted(.number.locale(Locale(identifier: "ar@numbers=arab")).grouping(.never))
}

/// "تصحيح واحد / تصحيحين / ٣ تصحيحات"
func correctionsLabel(_ n: Int) -> String {
    switch n {
    case 0: return "بدون تصحيح"
    case 1: return "تصحيح واحد بس"
    case 2: return "تصحيحين بس"
    case 3...10: return "\(ar(n)) تصحيحات"
    default: return "\(ar(n)) تصحيح"
    }
}
