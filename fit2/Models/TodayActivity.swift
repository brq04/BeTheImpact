import Foundation

/// How far the user got in today's workout. The Home card draws it.
struct TodayActivity: Equatable {
    let setsDone: Int           // finished to the last rep
    let sets: Int
    let accuracy: Double?       // 0–1, `nil` before the first finished set
    var minutes = 0
    var health: WorkoutHealth?  // `nil` hides the line of the minutes, the heart rate and the calories

    // MARK: - Drawing

    /// 0–1
    var setsProgress: Double { sets > 0 ? Double(setsDone) / Double(sets) : 0 }

    // MARK: - Texts

    /// "95%", or a dash before the first set.
    var accuracyText: String { percent.map { "\($0.arabic)%" } ?? "—" }

    /// One sentence for VoiceOver.
    var spokenText: String {
        var parts = [String(localized: "نشاطك اليوم"),
                     String(localized: "المجموعات \(setsDone.arabic) من \(sets.arabic)")]
        if let percent { parts.append(String(localized: "العدّات الصحيحة \(percent.arabic) بالمئة")) }
        if let health {
            parts.append(minutes.counted(.minute))
            if let heartRate = health.heartRate { parts.append(String(localized: "متوسط النبض \(heartRate.arabic)")) }
            parts.append(health.calories.counted(.calorie))
        }
        return parts.joined(separator: ". ")
    }

    private var percent: Int? { accuracy.map { Int(($0 * 100).rounded()) } }
}

extension TodayActivity {
    init(_ summary: WorkoutSummary) {
        setsDone = summary.results.reduce(0) { $0 + $1.setsDone }
        sets = summary.results.reduce(0) { $0 + $1.sets }
        accuracy = summary.totalReps > 0 ? Double(summary.correctReps) / Double(summary.totalReps) : nil
        minutes = summary.minutes
    }

    /// Nothing done yet today.
    init(notStarted plan: TrainingPlan) {
        self.init(setsDone: 0, sets: plan.exercises.reduce(0) { $0 + $1.sets }, accuracy: nil)
    }
}
