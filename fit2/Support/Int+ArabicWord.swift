import Foundation

extension Int {
    /// The number as a word: 9 → "تسعة".
    var arabicWord: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .spellOut
        formatter.locale = Locale(identifier: "ar")
        return formatter.string(from: NSNumber(value: self)) ?? arabic
    }
}
