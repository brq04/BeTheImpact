import Foundation

/// One exercise line in the summary.
struct ExerciseResult {
    let name: String
    let done: Int
    let target: Int
    let unit: String        // "عدّة" or "ثانية"

    var progress: Double {
        target > 0 ? min(Double(done) / Double(target), 1) : 0
    }
}

struct WorkoutSummary {
    let workoutName: String
    let accuracy: Int       // 0–100
    let correctReps: Int
    let totalReps: Int
    let corrections: Int
    let minutes: Int
    let calories: Int
    let results: [ExerciseResult]

    var accuracyProgress: Double { Double(accuracy) / 100 }
}

enum Feeling: CaseIterable {
    case easy
    case right
    case hard

    var title: String {
        switch self {
        case .easy: "سهل"
        case .right: "مناسب"
        case .hard: "صعب"
        }
    }
}

/// One exercise line in today's plan.
struct PlanExercise {
    enum Status {
        case skipped
        case next
        case upcoming
    }

    let name: String
    let detail: String
    let status: Status
}

struct WorkoutPlan {
    let name: String
    let detail: String
    let muscles: [String]
    let exercises: [PlanExercise]

    var nextExerciseName: String? {
        exercises.first { $0.status == .next }?.name
    }
}

