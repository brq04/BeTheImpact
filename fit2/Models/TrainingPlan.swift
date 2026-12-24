import Foundation

/// The three ready plans.
enum TrainingPlan: String, CaseIterable, Codable, Identifiable {
    case fullBody
    case lowerBody
    case upperBody

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fullBody: "الجسم كامل"
        case .lowerBody: "الجزء السفلي"
        case .upperBody: "الجزء العلوي"
        }
    }

    var exercises: [Exercise] {
        switch self {
        case .fullBody: [.squat, .plank, .kneePushUp]
        case .lowerBody: [.squat, .lunge, .gluteBridge]
        case .upperBody: [.kneePushUp, .plank, .superman]
        }
    }

    var muscles: [Muscle] {
        switch self {
        case .fullBody: [.quads, .abs, .chest]
        case .lowerBody: [.quads, .glutes]
        case .upperBody: [.chest, .abs, .lowerBack]
        }
    }

    /// "15 دقيقة · 3 تمارين"
    var detail: String { "15 دقيقة · \(exercises.count.arabic) تمارين" }

    /// "سكوات · بلانك · ضغط على الركبة"
    var exercisesText: String { exercises.map(\.name).joined(separator: " · ") }

    /// "سكوات · المجموعة 2 من 3"
    func positionText(exerciseIndex: Int, setNumber: Int) -> String {
        let exercise = exercises[min(exerciseIndex, exercises.count - 1)]
        return "\(exercise.name) · المجموعة \(setNumber.arabic) من \(exercise.sets.arabic)"
    }
}
