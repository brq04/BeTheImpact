import Foundation

/// A plan: one of the ready ones, the first try in the onboarding, or one the user made.
struct TrainingPlan: Identifiable, Hashable {
    /// "fullBody", "lowerBody", "upperBody", "trial", or the id of a plan the user made.
    let id: String
    let title: String
    /// Only exercises the team's detection code can count.
    let exercises: [TrainingExercise]
    let muscles: [Muscle]
    let equipment: String
    let minutes: Int            // an estimate, not a goal
    let isCustom: Bool

    static let fullBody = TrainingPlan(
        id: "fullBody", title: String(localized: "الجسم كامل"), exercises: [.squat, .pushUp, .lunge],
        muscles: [.quads, .glutes, .chest], equipment: String(localized: "بدون أدوات"), minutes: 15, isCustom: false)

    static let lowerBody = TrainingPlan(
        id: "lowerBody", title: String(localized: "الجزء السفلي"), exercises: [.squat, .lunge, .deadlift],
        muscles: [.quads, .glutes, .hamstrings], equipment: String(localized: "تحتاج دمبل"), minutes: 15, isCustom: false)

    static let upperBody = TrainingPlan(
        id: "upperBody", title: String(localized: "الجزء العلوي"), exercises: [.shoulderPress, .row, .curl],
        muscles: [.shoulders, .upperBack, .biceps], equipment: String(localized: "تحتاج دمبل"), minutes: 15, isCustom: false)

    /// The first try in the onboarding: three squats. Not offered in the plan list.
    static let trial: TrainingPlan = {
        var squat = TrainingExercise.squat
        squat.sets = 1
        squat.target = 3
        return TrainingPlan(id: "trial", title: String(localized: "تجربة"), exercises: [squat],
                            muscles: [.quads, .glutes], equipment: String(localized: "بدون أدوات"), minutes: 15, isCustom: false)
    }()

    static var allCases: [TrainingPlan] { [fullBody, lowerBody, upperBody, trial] }

    /// The plans the user can choose from.
    static var choices: [TrainingPlan] { [fullBody, lowerBody, upperBody] }

    /// A plan the user made. The equipment, the muscles and the time come from its exercises.
    static func custom(id: String, name: String, exercises: [TrainingExercise]) -> TrainingPlan {
        var muscles: [Muscle] = []
        for muscle in exercises.flatMap(\.muscles) where !muscles.contains(muscle) { muscles.append(muscle) }
        let needsDumbbells = exercises.contains(where: \.needsDumbbells)
        return TrainingPlan(id: id, title: name, exercises: exercises, muscles: Array(muscles.prefix(3)),
                            equipment: needsDumbbells ? String(localized: "تحتاج دمبل") : String(localized: "بدون أدوات"),
                            minutes: max(exercises.count * 5, 5), isCustom: true)
    }

    var sets: Int { exercises.reduce(0) { $0 + $1.sets } }

    /// "حوالي 15 دقيقة · 3 تمارين"
    var detail: String { String(localized: "حوالي \(minutes.counted(.minute)) · \(exercises.count.counted(.exercise))") }

    /// "سكوات · تمرين الضغط · لانجز"
    var exercisesText: String { exercises.map(\.name).joined(separator: " · ") }

    /// "سكوات · المجموعة 2 من 3"
    func positionText(exerciseIndex: Int, setNumber: Int) -> String {
        let exercise = exercises[min(exerciseIndex, exercises.count - 1)]
        return String(localized: "\(exercise.name) · المجموعة \(setNumber.arabic) من \(exercise.sets.arabic)")
    }
}
