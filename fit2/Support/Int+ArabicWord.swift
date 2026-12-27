import Foundation

extension Int {
    /// The number as a word: 9 → "تسعة". Same words as the team's voice coach.
    /// In other languages the system spells it out: 9 → "nine".
    var arabicWord: String {
        guard Locale.appIsArabic else {
            guard (1...20).contains(self) else { return arabic }
            let formatter = NumberFormatter()
            formatter.numberStyle = .spellOut
            formatter.locale = .current
            return formatter.string(from: NSNumber(value: self)) ?? arabic
        }
        let words = ["واحد", "اثنان", "ثلاثة", "أربعة", "خمسة", "ستة", "سبعة", "ثمانية", "تسعة", "عشرة",
                     "أحد عشر", "اثنا عشر", "ثلاثة عشر", "أربعة عشر", "خمسة عشر", "ستة عشر",
                     "سبعة عشر", "ثمانية عشر", "تسعة عشر", "عشرون"]
        return words.indices.contains(self - 1) ? words[self - 1] : arabic
    }
}
