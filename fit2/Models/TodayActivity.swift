import Foundation

/// Today's numbers. `nil` means no value yet.
struct TodayActivity {
    var sets: Int
    var setsGoal: Int
    var calories: Int?      // hidden until Health is connected
    var caloriesGoal: Int
    var accuracy: Int?      // correct from the first try, 0–100

    var setsProgress: Double { progress(sets, of: setsGoal) }
    var caloriesProgress: Double { progress(calories ?? 0, of: caloriesGoal) }
    var accuracyProgress: Double { Double(accuracy ?? 0) / 100 }

    private func progress(_ value: Int, of goal: Int) -> Double {
        goal > 0 ? min(Double(value) / Double(goal), 1) : 0
    }
}
