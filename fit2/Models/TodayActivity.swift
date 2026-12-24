import Foundation

/// Today's summary from Health. `nil` means no value yet.
struct TodayActivity {
    var minutes: Int
    var minutesGoal: Int
    var calories: Int
    var caloriesGoal: Int
    var accuracy: Int?      // correct reps, 0–100

    var minutesProgress: Double { progress(minutes, of: minutesGoal) }
    var caloriesProgress: Double { progress(calories, of: caloriesGoal) }
    var accuracyProgress: Double { Double(accuracy ?? 0) / 100 }

    private func progress(_ value: Int, of goal: Int) -> Double {
        goal > 0 ? min(Double(value) / Double(goal), 1) : 0
    }
}
