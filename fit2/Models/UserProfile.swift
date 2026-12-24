import Foundation
import SwiftData

/// The user. There is only one, and it stays on the device.
@Model
final class UserProfile {
    var name: String = ""
    var planID: String?         // nil until the user picks a schedule
    var joinedAt: Date = Date.now

    init(name: String = "", plan: TrainingPlan? = nil) {
        self.name = name
        planID = plan?.rawValue
    }

    var plan: TrainingPlan? {
        get { planID.flatMap(TrainingPlan.init) }
        set { planID = newValue?.rawValue }
    }
}

/// Totals of all finished workouts.
struct ProfileTotals {
    var workouts = 0
    var minutes = 0
    var correctReps = 0
    var totalReps = 0

    /// 0–100. `nil` before the first workout.
    var accuracy: Int? {
        totalReps > 0 ? Int((Double(correctReps) / Double(totalReps) * 100).rounded()) : nil
    }
}
