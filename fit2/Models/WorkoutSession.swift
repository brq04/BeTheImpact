import Foundation
import SwiftData

/// One workout, finished or not.
@Model
final class WorkoutSession {
    var planID: String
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
        planID = plan.rawValue
    }

    var plan: TrainingPlan { TrainingPlan(rawValue: planID) ?? .fullBody }

    var positionText: String { plan.positionText(exerciseIndex: exerciseIndex, setNumber: setNumber) }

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
