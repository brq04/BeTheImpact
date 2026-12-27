import Foundation

/// One exercise line in the summary.
struct ExerciseResult {
    let name: String
    let done: Int
    let target: Int

    var progress: Double {
        target > 0 ? min(Double(done) / Double(target), 1) : 0
    }
}

struct WorkoutSummary {
    let workoutName: String
    let correctReps: Int    // correct from the first try
    let totalReps: Int
    let corrections: Int
    let setsDone: Int       // finished to the last rep
    let minutes: Int
    let calories: Int?      // nil until Health is connected
    let results: [ExerciseResult]

    /// 0–100
    var accuracy: Int {
        totalReps > 0 ? Int((Double(correctReps) / Double(totalReps) * 100).rounded()) : 0
    }

    var accuracyProgress: Double { Double(accuracy) / 100 }
}

enum Feeling: String, CaseIterable {
    case easy
    case right
    case hard

    var title: String {
        switch self {
        case .easy: String(localized: "سهل")
        case .right: String(localized: "مناسب")
        case .hard: String(localized: "صعب")
        }
    }
}

/// One exercise line in today's plan.
struct PlanExercise: Identifiable {
    enum Status {
        case done
        case skipped
        case next
        case upcoming
    }

    let id: String          // the exercise id
    let name: String
    let detail: String
    let picture: ExercisePicture
    let status: Status
    var canReturn = false
}

/// The plan screen: the chosen plan, and where each exercise stands today.
struct TodayPlan {
    let plan: TrainingPlan
    let exercises: [PlanExercise]
}

extension WorkoutSummary {
    init(plan: TrainingPlan, progress: WorkoutProgress) {
        func sets(of exercise: TrainingExercise) -> [SetResult] {
            progress.sets.filter { $0.exerciseID == exercise.id }
        }

        workoutName = plan.title
        setsDone = plan.exercises.reduce(0) { total, exercise in
            total + sets(of: exercise).filter { $0.counted >= exercise.target }.count
        }
        correctReps = progress.sets.reduce(0) { $0 + $1.correct }
        totalReps = progress.sets.reduce(0) { $0 + $1.counted }
        corrections = progress.corrections
        minutes = max(progress.seconds / 60, 1)
        calories = nil
        results = plan.exercises.map { exercise in
            ExerciseResult(name: exercise.name, done: sets(of: exercise).reduce(0) { $0 + $1.correct },
                           target: exercise.sets * exercise.target)
        }
    }
}
