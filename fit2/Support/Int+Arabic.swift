import Foundation

extension Int {
    /// Arabic-Indic digits (٠١٢٣), without grouping separators.
    var arabic: String {
        formatted(.number.locale(Locale(identifier: "ar@numbers=arab")).grouping(.never))
    }
}
