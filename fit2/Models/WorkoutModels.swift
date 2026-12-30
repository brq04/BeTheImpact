import Foundation

/// One exercise line in the summary.
struct ExerciseResult: Identifiable {
    let id: String          // the exercise id
    let name: String
    let correct: Int        // correct from the first try
    let counted: Int
    let target: Int
    let setsDone: Int       // finished to the last rep
    let sets: Int
    let isSkipped: Bool

    /// Counted, but only after a correction.
    var fixed: Int { counted - correct }

    /// 0–1
    var accuracy: Double { counted > 0 ? Double(correct) / Double(counted) : 0 }

    // MARK: - Texts

    /// "10 من 12 عدّة"
    var spokenScore: String { String(localized: "\(correct.arabic) من \(target.counted(.rep))") }

    /// How far the user got before leaving: "أنجزته", "مجموعتان من 3", "8 عدّات", "تخطّيته" or "لم تبدأه".
    var statusText: String {
        if setsDone == sets { return String(localized: "أنجزته") }
        if setsDone > 0 { return String(localized: "\(setsDone.counted(.set)) من \(sets.arabic)") }
        if counted > 0 { return counted.counted(.rep) }
        return isSkipped ? String(localized: "تخطّيته") : String(localized: "لم تبدأه")
    }
}

struct WorkoutSummary {
    let plan: TrainingPlan
    let correctReps: Int    // correct from the first try
    let totalReps: Int
    let minutes: Int
    let results: [ExerciseResult]

    /// Trained exercises first, in their order. The skipped ones after them.
    var orderedResults: [ExerciseResult] {
        results.filter { $0.counted > 0 } + results.filter { $0.counted == 0 }
    }

    // MARK: - What went best, and what to work on

    private var trained: [ExerciseResult] { results.filter { $0.counted > 0 } }

    /// Every rep was right from the first try.
    var isPerfect: Bool { totalReps > 0 && correctReps == totalReps }

    /// The most accurate exercise. `nil` when there is nothing to compare it with.
    var best: ExerciseResult? {
        guard trained.count > 1 else { return nil }
        return trained.max { ($0.accuracy, $0.correct) < ($1.accuracy, $1.correct) }
    }

    /// The exercise with the most corrected reps. Never the best one, so the two lines do not disagree.
    var focus: ExerciseResult? {
        trained.filter { $0.fixed > 0 && $0.id != best?.id }.max { $0.fixed < $1.fixed }
    }

    // MARK: - Texts

    /// Under the big number: "عدّة صحيحة من 96"
    var scoreCaption: String {
        String(localized: "\(correctReps.word(.correctRep)) من \(totalReps.arabic)")
    }

    /// The number and its caption in one sentence: "87 عدّة صحيحة من 96"
    var spokenScore: String {
        String(localized: "\(correctReps.counted(.correctRep)) من \(totalReps.arabic)")
    }

    /// "سكوات: 34 من 36"
    var bestText: String? {
        if isPerfect && results.count > 1 { return String(localized: "كل تمارينك، بلا تصحيح.") }
        return best.map { String(localized: "\($0.name): \($0.correct.arabic) من \($0.target.arabic)") }
    }

    /// "تمرين الضغط: 6 عدّات احتاجت تصحيحًا"
    var focusText: String? { focus.map { "\($0.name): \($0.fixed.counted(.fixedRep))" } }
}

/// The app does not ask for it any more. It stays so workouts saved by an older version open as they are.
enum Feeling: String {
    case easy
    case right
    case hard
}

/// One exercise line in today's plan.
struct PlanExercise: Identifiable {
    enum Status {
        case done
        case skipped
        case here       // the user stopped in the middle of it
        case next
        case upcoming
    }

    let id: String          // the exercise id
    let name: String
    let sets: Int
    let reps: Int           // in each set
    var progress: String?   // "أنهيت مجموعة من 3", in the middle of an exercise
    let picture: ExercisePicture
    let status: Status
    var canReturn = false
    var canChoose = false       // after skipping: the user can start it now
}

/// The plan screen: the chosen plan, and where each exercise stands today.
struct TodayPlan {
    let plan: TrainingPlan
    let exercises: [PlanExercise]
}

extension WorkoutSummary {
    init(plan: TrainingPlan, progress: WorkoutProgress) {
        self.plan = plan
        correctReps = progress.sets.reduce(0) { $0 + $1.correct }
        totalReps = progress.sets.reduce(0) { $0 + $1.counted }
        minutes = max(progress.seconds / 60, 1)
        results = plan.exercises.map { exercise in
            let sets = progress.sets.filter { $0.exerciseID == exercise.id }
            return ExerciseResult(id: exercise.id, name: exercise.name,
                                  correct: sets.reduce(0) { $0 + $1.correct },
                                  counted: sets.reduce(0) { $0 + $1.counted },
                                  target: exercise.sets * exercise.target,
                                  setsDone: sets.filter { $0.counted >= exercise.target }.count,
                                  sets: exercise.sets,
                                  isSkipped: progress.skippedIDs.contains(exercise.id))
        }
    }
}
