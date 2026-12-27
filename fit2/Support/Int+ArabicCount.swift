import Foundation

/// A noun that changes with its number, as Arabic does.
/// Each form has its own key, so a language with fewer forms (English) can repeat the same word.
struct CountedNoun {
    let one: String
    let two: String
    let few: String         // 3 to 10
    let many: String        // the rest

    static let second = CountedNoun(
        one: String(localized: "count.second.one", defaultValue: "ثانية واحدة"),
        two: String(localized: "count.second.two", defaultValue: "ثانيتان"),
        few: String(localized: "count.second.few", defaultValue: "ثوانٍ"),
        many: String(localized: "count.second.many", defaultValue: "ثانية"))
    static let minute = CountedNoun(
        one: String(localized: "count.minute.one", defaultValue: "دقيقة واحدة"),
        two: String(localized: "count.minute.two", defaultValue: "دقيقتان"),
        few: String(localized: "count.minute.few", defaultValue: "دقائق"),
        many: String(localized: "count.minute.many", defaultValue: "دقيقة"))
    static let rep = CountedNoun(
        one: String(localized: "count.rep.one", defaultValue: "عدّة واحدة"),
        two: String(localized: "count.rep.two", defaultValue: "عدّتان"),
        few: String(localized: "count.rep.few", defaultValue: "عدّات"),
        many: String(localized: "count.rep.many", defaultValue: "عدّة"))
    static let set = CountedNoun(
        one: String(localized: "count.set.one", defaultValue: "مجموعة واحدة"),
        two: String(localized: "count.set.two", defaultValue: "مجموعتان"),
        few: String(localized: "count.set.few", defaultValue: "مجموعات"),
        many: String(localized: "count.set.many", defaultValue: "مجموعة"))
    static let exercise = CountedNoun(
        one: String(localized: "count.exercise.one", defaultValue: "تمرين واحد"),
        two: String(localized: "count.exercise.two", defaultValue: "تمرينان"),
        few: String(localized: "count.exercise.few", defaultValue: "تمارين"),
        many: String(localized: "count.exercise.many", defaultValue: "تمرينًا"))
    static let calorie = CountedNoun(
        one: String(localized: "count.calorie.one", defaultValue: "سعرة واحدة"),
        two: String(localized: "count.calorie.two", defaultValue: "سعرتان"),
        few: String(localized: "count.calorie.few", defaultValue: "سعرات"),
        many: String(localized: "count.calorie.many", defaultValue: "سعرة"))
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
