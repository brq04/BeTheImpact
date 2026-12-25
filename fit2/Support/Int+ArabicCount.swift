import Foundation

/// A noun that changes with its number, as Arabic does.
struct CountedNoun {
    let one: String
    let two: String
    let few: String         // 3 to 10
    let many: String        // the rest

    static let second = CountedNoun(one: "ثانية واحدة", two: "ثانيتان", few: "ثوانٍ", many: "ثانية")
    static let minute = CountedNoun(one: "دقيقة واحدة", two: "دقيقتان", few: "دقائق", many: "دقيقة")
    static let rep = CountedNoun(one: "عدّة واحدة", two: "عدّتان", few: "عدّات", many: "عدّة")
    static let set = CountedNoun(one: "مجموعة واحدة", two: "مجموعتان", few: "مجموعات", many: "مجموعة")
    static let exercise = CountedNoun(one: "تمرين واحد", two: "تمرينان", few: "تمارين", many: "تمرينًا")
    static let calorie = CountedNoun(one: "سعرة واحدة", two: "سعرتان", few: "سعرات", many: "سعرة")
}

extension Int {
    /// 1 → "دقيقة واحدة", 2 → "دقيقتان", 5 → "5 دقائق", 15 → "15 دقيقة".
    func counted(_ noun: CountedNoun) -> String {
        switch self {
        case 1: noun.one
        case 2: noun.two
        default: "\(arabic) \((3...10).contains(self % 100) ? noun.few : noun.many)"
        }
    }
}
