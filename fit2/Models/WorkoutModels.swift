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
    let correctReps: Int    // correct from the first try
    let totalReps: Int
    let corrections: Int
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
        case .easy: "سهل"
        case .right: "مناسب"
        case .hard: "صعب"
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
    let status: Status
    var canReturn = false
}

/// The plan screen: the chosen plan, and where each exercise stands today.
struct TodayPlan {
    let plan: TrainingPlan
    let exercises: [PlanExercise]
}

/// One finished set.
struct SetResult: Equatable {
    let exerciseID: String
    let setNumber: Int
    let counted: Int        // reps or seconds
    let correct: Int        // correct from the first try
}

/// Where the user is in the workout, and what they did so far.
/// This is what gets saved, and what the workout starts again from.
struct WorkoutProgress: Equatable {
    var exerciseIndex = 0
    var setNumber = 1
    var repsDone = 0
    var correctInSet = 0
    var sets: [SetResult] = []
    var skippedIDs: [String] = []
    var corrections = 0
    var seconds = 0         // training time, without pauses
    var feeling: Feeling?
    var isFinished = false
}

extension WorkoutSummary {
    init(plan: TrainingPlan, progress: WorkoutProgress) {
        func sets(of exercise: Exercise) -> [SetResult] {
            progress.sets.filter { $0.exerciseID == exercise.id }
        }
        let repSets = plan.exercises.filter { $0.unit == .reps }.flatMap(sets)

        workoutName = plan.title
        correctReps = repSets.reduce(0) { $0 + $1.correct }
        totalReps = repSets.reduce(0) { $0 + $1.counted }
        corrections = progress.corrections
        minutes = max(progress.seconds / 60, 1)
        calories = nil
        results = plan.exercises.map { exercise in
            ExerciseResult(name: exercise.name, done: sets(of: exercise).reduce(0) { $0 + $1.correct },
                           target: exercise.sets * exercise.target,
                           unit: exercise.unit == .reps ? "عدّة" : "ثانية")
        }
    }
}
