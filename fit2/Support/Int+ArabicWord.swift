import Foundation

extension Int {
    /// The number as a word: 9 → "تسعة". Same words as the team's voice coach.
    var arabicWord: String {
        let words = ["واحد", "اثنان", "ثلاثة", "أربعة", "خمسة", "ستة", "سبعة", "ثمانية", "تسعة", "عشرة",
                     "أحد عشر", "اثنا عشر", "ثلاثة عشر", "أربعة عشر", "خمسة عشر", "ستة عشر",
                     "سبعة عشر", "ثمانية عشر", "تسعة عشر", "عشرون"]
        return words.indices.contains(self - 1) ? words[self - 1] : arabic
    }
}
