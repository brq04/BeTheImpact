import Foundation

/// Everything the app remembers about the user.
struct UserProfile: Codable, Equatable {
    var name = ""
    var plan: TrainingPlan?         // nil until the user picks a schedule
    var workoutsDone = 0
    var minutes = 0
    var correctReps = 0
    var totalReps = 0

    /// 0–100. `nil` before the first workout.
    var accuracy: Int? {
        totalReps > 0 ? Int((Double(correctReps) / Double(totalReps) * 100).rounded()) : nil
    }
}
