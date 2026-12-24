import Foundation

// Sample data for previews only.
extension WorkoutViewModel {
    static func preview(_ state: WorkoutState) -> WorkoutViewModel {
        WorkoutViewModel(state: state,
                         exerciseName: "سكوات",
                         setNumber: 2,
                         setsTotal: 3,
                         repsDone: sampleReps(for: state),
                         repsTarget: 12,
                         isWatchConnected: true,
                         plan: .preview,
                         summary: .preview,
                         movementName: "نزول",
                         liveCue: "انزل قليلًا، باقي 4 درجات",
                         mistakeTitle: "ركبتاك مائلتان للداخل",
                         mistakeFix: "اجعل ركبتيك على خط أصابع قدميك.")
    }

    private static func sampleReps(for state: WorkoutState) -> Int {
        switch state {
        case .counted: 9
        case .resting: 10
        default: 8
        }
    }
}

extension WorkoutPlan {
    static let preview = WorkoutPlan(
        name: "الجسم كامل",
        detail: "15 دقيقة · 3 تمارين",
        muscles: ["الفخذ", "البطن", "الصدر"],
        exercises: [
            PlanExercise(name: "سكوات", detail: "أنهيت مجموعة 1 من 3", status: .skipped),
            PlanExercise(name: "بلانك", detail: "3 مجموعات × 30 ثانية", status: .next),
            PlanExercise(name: "ضغط على الركبة", detail: "3 مجموعات × 8", status: .upcoming)
        ])
}

extension WorkoutSummary {
    static let preview = WorkoutSummary(
        workoutName: "الجسم كامل",
        accuracy: 85,
        correctReps: 51,
        totalReps: 60,
        corrections: 7,
        minutes: 15,
        calories: 120,
        results: [
            ExerciseResult(name: "سكوات", done: 29, target: 36, unit: "عدّة"),
            ExerciseResult(name: "بلانك", done: 80, target: 90, unit: "ثانية"),
            ExerciseResult(name: "ضغط على الركبة", done: 22, target: 24, unit: "عدّة")
        ])
}
