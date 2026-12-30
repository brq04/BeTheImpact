import Foundation

/// How many sets and reps the user wants in each exercise. Saved on the phone, per exercise.
/// Without a choice an exercise keeps the numbers it came with. The first try in the onboarding never changes.
enum ExerciseVolume {
    static let sets = 1...6
    static let reps = 3...30

    private static let key = "exerciseVolume"

    /// exercise id → [sets, reps]
    private static var saved: [String: [Int]] {
        get { UserDefaults.standard.dictionary(forKey: key) as? [String: [Int]] ?? [:] }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }

    static func save(exerciseID: String, sets newSets: Int, reps newReps: Int) {
        var all = saved
        all[exerciseID] = [newSets.clamped(to: sets), newReps.clamped(to: reps)]
        saved = all
    }

    static func reset(exerciseID: String) {
        var all = saved
        all[exerciseID] = nil
        saved = all
    }

    static func apply(to exercise: TrainingExercise) -> TrainingExercise {
        guard let numbers = saved[exercise.id], numbers.count == 2 else { return exercise }
        var changed = exercise
        changed.sets = numbers[0].clamped(to: sets)
        changed.target = numbers[1].clamped(to: reps)
        return changed
    }

    static func apply(to plan: TrainingPlan) -> TrainingPlan {
        guard plan.id != TrainingPlan.trial.id else { return plan }
        return TrainingPlan(id: plan.id, title: plan.title, exercises: plan.exercises.map(apply(to:)),
                            equipment: plan.equipment, minutes: plan.minutes, isCustom: plan.isCustom)
    }
}

private extension Int {
    func clamped(to range: ClosedRange<Int>) -> Int { Swift.min(Swift.max(self, range.lowerBound), range.upperBound) }
}
