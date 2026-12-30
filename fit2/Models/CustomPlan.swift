import Foundation
import SwiftData

/// How many sets, and how many reps in each set, the user chose for one exercise of a plan.
struct ExerciseAmount: Codable, Hashable {
    var sets: Int
    var reps: Int

    static let setsRange = 1...10
    static let repsRange = 1...50
}

/// A plan the user made. Only the exercise ids and the amounts are saved, so the exercises themselves stay in the app.
@Model
final class CustomPlan {
    var id: String = UUID().uuidString
    var name: String = ""
    var exerciseIDs: [String] = []
    var amounts: [String: ExerciseAmount] = [:]     // by exercise id; an exercise with no entry keeps its own sets and reps
    var createdAt: Date = Date.now

    init(name: String, exerciseIDs: [String], amounts: [String: ExerciseAmount] = [:]) {
        self.name = name
        self.exerciseIDs = exerciseIDs
        self.amounts = amounts
    }

    var plan: TrainingPlan {
        .custom(id: id, name: name,
                exercises: exerciseIDs.compactMap(TrainingExercise.with(id:)).map { $0.applying(amounts[$0.id]) })
    }
}
