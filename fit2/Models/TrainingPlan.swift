import Foundation

/// The three ready plans.
enum TrainingPlan: String, CaseIterable, Codable, Identifiable {
    case fullBody
    case lowerBody
    case upperBody
    /// The first try in the onboarding: three squats. Not offered in the plan list.
    case trial

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fullBody: String(localized: "كامل الجسم")
        case .lowerBody: String(localized: "الجزء السفلي")
        case .upperBody: String(localized: "الجزء العلوي")
        case .trial: String(localized: "تجربة")
        }
    }

    /// The plans the user can choose from.
    static var choices: [TrainingPlan] { allCases.filter { $0 != .trial } }

    /// Only exercises the team's detection code can count.
    var exercises: [TrainingExercise] {
        switch self {
        case .fullBody: [.squat, .pushUp, .lunge]
        case .lowerBody: [.squat, .lunge, .deadlift]
        case .upperBody: [.shoulderPress, .row, .curl]
        case .trial:
            {
                var squat = TrainingExercise.squat
                squat.sets = 1
                squat.target = 3
                return [squat]
            }()
        }
    }

    /// The exercise whose picture stands for the whole plan.
    var cover: TrainingExercise {
        switch self {
        case .fullBody, .trial: .squat
        case .lowerBody: .deadlift
        case .upperBody: .row
        }
    }

    var equipment: String {
        switch self {
        case .fullBody: String(localized: "بدون أدوات")
        case .trial: String(localized: "بدون أدوات")
        case .lowerBody, .upperBody: String(localized: "تحتاج دمبل")
        }
    }

    var minutes: Int { 15 }     // an estimate, not a goal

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
