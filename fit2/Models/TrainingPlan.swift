import Foundation

/// A plan: one of the ready ones, the first try in the onboarding, or one the user made.
struct TrainingPlan: Identifiable, Hashable {
    /// "fullBody", "lowerBody", "upperBody", "trial", or the id of a plan the user made.
    let id: String
    let title: String
    /// Only exercises the team's detection code can count.
    let exercises: [TrainingExercise]
    let equipment: String
    let minutes: Int            // an estimate, not a goal
    let isCustom: Bool

    static let fullBody = TrainingPlan(
        id: "fullBody", title: String(localized: "كامل الجسم"), exercises: [.squat, .pushUp, .lunge],
        equipment: String(localized: "بدون أدوات"), minutes: 15, isCustom: false)

    // تعديل: كلمة "دمبل" صارت "وزن" في كل نصوص التطبيق (الخطط، والتمارين، والتصحيح)، وترجمتها صارت "weight".
    static let lowerBody = TrainingPlan(
        id: "lowerBody", title: String(localized: "الجزء السفلي"), exercises: [.squat, .lunge, .deadlift],
        equipment: String(localized: "تحتاج وزن"), minutes: 15, isCustom: false)

    static let upperBody = TrainingPlan(
        id: "upperBody", title: String(localized: "الجزء العلوي"), exercises: [.shoulderPress, .row, .curl],
        equipment: String(localized: "تحتاج وزن"), minutes: 15, isCustom: false)

    /// The first try in the onboarding: three squats. Not offered in the plan list.
    static let trial: TrainingPlan = {
        var squat = TrainingExercise.squat
        squat.sets = 1
        squat.target = 3
        return TrainingPlan(id: "trial", title: String(localized: "تجربة"), exercises: [squat],
                            equipment: String(localized: "بدون أدوات"), minutes: 15, isCustom: false)
    }()

    static var allCases: [TrainingPlan] { [fullBody, lowerBody, upperBody, trial] }

    /// The plans the user can choose from.
    static var choices: [TrainingPlan] { [fullBody, lowerBody, upperBody] }

    /// A plan the user made. The equipment and the time come from its exercises.
    static func custom(id: String, name: String, exercises: [TrainingExercise]) -> TrainingPlan {
        let needsDumbbells = exercises.contains(where: \.needsDumbbells)
        return TrainingPlan(id: id, title: name, exercises: exercises,
                            equipment: needsDumbbells ? String(localized: "تحتاج وزن") : String(localized: "بدون أدوات"),
                            minutes: max(exercises.count * 5, 5), isCustom: true)
    }

    /// The exercise whose picture stands for the whole plan.
    var cover: TrainingExercise {
        switch id {
        case Self.lowerBody.id: .deadlift
        case Self.upperBody.id: .row
        default: exercises[0]
        }
    }

    /// "نحو 15 دقيقة"
    var durationText: String { String(localized: "نحو \(minutes.counted(.minute))") }

    /// "سكوات، تمرين الضغط، لانجز"
    var exercisesText: String { exercises.map(\.name).joined(separator: Locale.appIsArabic ? "، " : ", ") }

    /// "سكوات، المجموعة 2 من 3"
    func positionText(exerciseIndex: Int, setNumber: Int) -> String {
        let exercise = exercises[min(exerciseIndex, exercises.count - 1)]
        return String(localized: "\(exercise.name)، المجموعة \(setNumber.arabic) من \(exercise.sets.arabic)")
    }
}
