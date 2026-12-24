import Foundation

/// Today's numbers. `nil` means no value yet.
struct TodayActivity {
    var minutes: Int
    var minutesGoal: Int?   // the plan's minutes. nil once the workout is done, so the ring is full
    var calories: Int?      // hidden until Health is connected
    var caloriesGoal: Int
    var accuracy: Int?      // correct from the first try, 0–100

    var minutesProgress: Double { minutesGoal.map { progress(minutes, of: $0) } ?? 1 }
    var caloriesProgress: Double { progress(calories ?? 0, of: caloriesGoal) }
    var accuracyProgress: Double { Double(accuracy ?? 0) / 100 }

    private func progress(_ value: Int, of goal: Int) -> Double {
        goal > 0 ? min(Double(value) / Double(goal), 1) : 0
    }
}
