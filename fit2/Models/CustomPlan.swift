import Foundation
import SwiftData

/// A plan the user made. Only the exercise ids are saved, so the exercises themselves stay in the app.
@Model
final class CustomPlan {
    var id: String = UUID().uuidString
    var name: String = ""
    var exerciseIDs: [String] = []
    var createdAt: Date = Date.now

    init(name: String, exerciseIDs: [String]) {
        self.name = name
        self.exerciseIDs = exerciseIDs
    }

    var plan: TrainingPlan {
        .custom(id: id, name: name, exercises: exerciseIDs.compactMap(TrainingExercise.with(id:)))
    }
}
