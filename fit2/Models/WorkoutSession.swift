import Foundation
import SwiftData

/// One workout, finished or not.
@Model
final class WorkoutSession {
    var planID: String
    var planName: String?                // only for a plan the user made
    var planExerciseIDs: [String]?       // ...so the workout survives if the plan is deleted
    var startedAt: Date = Date.now
    var updatedAt: Date = Date.now
    var finishedAt: Date?       // nil while the user can still continue it

    // Where the user stopped
    var exerciseIndex: Int = 0
    var setNumber: Int = 1
    var repsDone: Int = 0
    var correctInSet: Int = 0

    var skippedIDs: [String] = []
    var corrections: Int = 0
    var seconds: Int = 0
    var feelingID: String?

    @Relationship(deleteRule: .cascade, inverse: \SetLog.session)
    var sets: [SetLog] = []

    init(plan: TrainingPlan) {
        planID = plan.id
        if plan.isCustom {
            planName = plan.title
            planExerciseIDs = plan.exercises.map(\.id)
        }
    }

    var plan: TrainingPlan {
        if let ready = TrainingPlan.allCases.first(where: { $0.id == planID }) { return ExerciseVolume.apply(to: ready) }
        if let planName, let planExerciseIDs {
            return ExerciseVolume.apply(to: .custom(id: planID, name: planName,
                                                    exercises: planExerciseIDs.compactMap(TrainingExercise.with(id:))))
        }
        return ExerciseVolume.apply(to: .fullBody)
    }

    var progress: WorkoutProgress {
        WorkoutProgress(exerciseIndex: exerciseIndex, setNumber: setNumber,
                        repsDone: repsDone, correctInSet: correctInSet,
                        sets: sets.map(\.result), skippedIDs: skippedIDs, corrections: corrections,
                        seconds: seconds, feeling: feelingID.flatMap(Feeling.init),
                        isFinished: finishedAt != nil)
    }

    var summary: WorkoutSummary { WorkoutSummary(plan: plan, progress: progress) }
}

/// One finished set of a workout.
@Model
final class SetLog {
    var exerciseID: String
    var setNumber: Int
    var counted: Int
    var correct: Int
    var session: WorkoutSession?

    init(_ result: SetResult) {
        exerciseID = result.exerciseID
        setNumber = result.setNumber
        counted = result.counted
        correct = result.correct
    }

    var result: SetResult {
        SetResult(exerciseID: exerciseID, setNumber: setNumber, counted: counted, correct: correct)
    }
}
