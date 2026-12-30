import Foundation

/// What the watch saved in Health during a workout.
struct WorkoutHealth: Equatable {
    let calories: Int
    let heartRate: Int?         // the average, in beats per minute

    /// `nil` without burned calories: no watch, no permission, or nothing measured yet. Home then hides the numbers.
    init?(calories: Double, heartRate: Double? = nil) {
        let calories = Int(calories.rounded())
        guard calories > 0 else { return nil }
        self.calories = calories
        self.heartRate = heartRate.map { Int($0.rounded()) }.flatMap { $0 > 0 ? $0 : nil }
    }
}
