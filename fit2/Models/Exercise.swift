import Foundation

enum ExerciseUnit {
    case reps
    case seconds
}

/// One exercise. The list is fixed in the app.
struct Exercise: Identifiable, Hashable {
    let id: String
    let name: String
    let sets: Int
    let target: Int             // reps or seconds in each set
    let unit: ExerciseUnit
    let muscles: [Muscle]       // work the most
    let support: [Muscle]       // help to keep balance
    let steps: [String]

    /// "3 مجموعات × 12"
    var detail: String {
        "\(sets.arabic) مجموعات × \(target.arabic)" + (unit == .seconds ? " ثانية" : "")
    }

    var musclesText: String { muscles.map(\.name).joined(separator: " · ") }

    var supportText: String { support.map(\.name).joined(separator: " · ") + " للثبات" }
}

extension Exercise {
    static let squat = Exercise(
        id: "squat", name: "سكوات", sets: 3, target: 12, unit: .reps,
        muscles: [.quads, .glutes], support: [.abs],
        steps: ["قف وقدماك بعرض كتفيك", "انزل كأنك تجلس على كرسي", "صدرك مرفوع، وركبتاك باتجاه أصابع قدميك"])

    static let plank = Exercise(
        id: "plank", name: "بلانك", sets: 3, target: 30, unit: .seconds,
        muscles: [.abs], support: [.lowerBack],
        steps: ["ساعداك على الأرض، ومرفقاك تحت كتفيك", "ارفع جسمك على أطراف قدميك", "جسمك خط واحد من رأسك إلى كعبيك"])

    static let kneePushUp = Exercise(
        id: "kneePushUp", name: "ضغط على الركبة", sets: 3, target: 8, unit: .reps,
        muscles: [.chest, .triceps], support: [.abs],
        steps: ["ركبتاك على الأرض، ويداك أوسع من كتفيك", "انزل بصدرك نحو الأرض ببطء", "ادفع الأرض وارجع"])

    static let lunge = Exercise(
        id: "lunge", name: "لنج", sets: 3, target: 10, unit: .reps,
        muscles: [.quads, .glutes], support: [.abs],
        steps: ["قف، ثم خذ خطوة كبيرة للأمام", "انزل حتى تقترب ركبتك الخلفية من الأرض", "ادفع بقدمك الأمامية وارجع"])

    static let gluteBridge = Exercise(
        id: "gluteBridge", name: "جسر الأرداف", sets: 3, target: 15, unit: .reps,
        muscles: [.glutes, .hamstrings], support: [.lowerBack],
        steps: ["استلقِ على ظهرك، واثنِ ركبتيك", "ارفع وركيك حتى يستقيم جسمك", "انزل ببطء"])

    static let superman = Exercise(
        id: "superman", name: "سوبرمان", sets: 3, target: 12, unit: .reps,
        muscles: [.lowerBack], support: [.glutes],
        steps: ["استلقِ على بطنك، وذراعاك للأمام", "ارفع ذراعيك وساقيك معًا", "انزل ببطء"])
}
