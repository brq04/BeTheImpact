import Foundation
import Observation

enum HomeState: CaseIterable {
    case noPlan
    case ready
    case inProgress
    case done
}

/// The screens Home can open.
enum HomeRoute: Hashable {
    case planPicker
    case plan
    case explanation(TrainingExercise)      // reading only
}

/// Everything the top card needs to draw itself.
struct HomeCardContent {
    let eyebrow: String
    let isSuccess: Bool
    let title: String
    let detail: String
    let buttonTitle: String
    let buttonSymbol: String
    let isPrimaryButton: Bool
    let exercisesDone: Int
    let exercisesTotal: Int      // 0 hides the progress bar
}

@Observable
final class HomeViewModel {
    // Navigation
    var path: [HomeRoute] = []
    var isWorkoutPresented = false

    /// The workout on the screen.
    private(set) var workout: TrainingViewModel?

    private let store: DataStore

    init(store: DataStore) {
        self.store = store
    }

    var state: HomeState {
        if store.profile.plan == nil { return .noPlan }
        if store.unfinishedSession != nil { return .inProgress }
        if store.sessionFinishedToday != nil { return .done }
        return .ready
    }

    var plan: TrainingPlan { store.profile.plan ?? .fullBody }

    // MARK: - Card

    var card: HomeCardContent {
        switch state {
        case .noPlan:
            HomeCardContent(eyebrow: "لا خطة لديك بعد", isSuccess: false, title: "اختر خطتك",
                            detail: "ثلاث خطط جاهزة. اختر ما يناسبك.",
                            buttonTitle: "اختر خطتك", buttonSymbol: "plus",
                            isPrimaryButton: true, exercisesDone: 0, exercisesTotal: 0)
        case .ready:
            HomeCardContent(eyebrow: "تمرين اليوم", isSuccess: false, title: plan.title, detail: plan.detail,
                            buttonTitle: "ابدأ التمرين", buttonSymbol: "bolt.fill",
                            isPrimaryButton: true, exercisesDone: 0, exercisesTotal: plan.exercises.count)
        case .inProgress:
            HomeCardContent(eyebrow: "توقّفت في المنتصف", isSuccess: false, title: plan.title,
                            detail: store.unfinishedSession?.positionText ?? "",
                            buttonTitle: "استأنف التمرين", buttonSymbol: "play.fill",
                            isPrimaryButton: true, exercisesDone: store.unfinishedSession?.exerciseIndex ?? 0,
                            exercisesTotal: plan.exercises.count)
        case .done:
            HomeCardContent(eyebrow: "أنهيت تمرين اليوم", isSuccess: true, title: "أحسنت",
                            detail: "استرح اليوم، أو كرّره إن أردت.",
                            buttonTitle: "كرّر التمرين", buttonSymbol: "arrow.counterclockwise",
                            isPrimaryButton: false, exercisesDone: plan.exercises.count,
                            exercisesTotal: plan.exercises.count)
        }
    }

    /// "3 تمارين" before starting, "1 من 3 تمارين" after.
    var progressText: String {
        let content = card
        return content.exercisesDone == 0
            ? content.exercisesTotal.counted(.exercise)
            : "\(content.exercisesDone.arabic) من \(content.exercisesTotal.counted(.exercise))"
    }

    // MARK: - Activity

    var activity: TodayActivity {
        let today = switch state {
        case .inProgress: store.unfinishedSession?.summary
        case .done: store.sessionFinishedToday?.summary
        default: nil as WorkoutSummary?
        }
        return TodayActivity(minutes: today?.minutes ?? 0,
                             minutesGoal: state == .done ? nil : plan.minutes,
                             calories: nil, caloriesGoal: 300,
                             accuracy: state == .done ? today?.accuracy : nil)
    }

    var accuracyText: String { activity.accuracy.map { "\($0.arabic)%" } ?? "—" }

    /// One sentence for VoiceOver.
    var activitySummary: String {
        var parts = ["نشاطك اليوم", "دقائق التمرين \(activity.minutes.arabic)"]
        if let goal = activity.minutesGoal {
            parts[1] += " من \(goal.arabic)"
        }
        if let calories = activity.calories {
            parts.append("السعرات \(calories.arabic) من \(activity.caloriesGoal.arabic)")
        }
        if let accuracy = activity.accuracy {
            parts.append("العدّات الصحيحة \(accuracy.arabic) بالمئة")
        }
        return parts.joined(separator: "، ")
    }

    // MARK: - Plan

    var todayPlan: TodayPlan {
        TodayPlan(plan: plan, exercises: plan.exercises.map {
            PlanExercise(id: $0.id, name: $0.name, detail: $0.detail, status: .upcoming)
        })
    }

    /// "التالي: شرح سكوات". The workout opens on the first exercise.
    var planButtonTitle: String { "التالي: شرح \(plan.exercises[0].name)" }

    // MARK: - Actions

    func cardButtonTapped() {
        switch state {
        case .noPlan: path = [.planPicker]
        case .ready, .done: path = [.plan]
        case .inProgress: startWorkout()
        }
    }

    func choosePlan(_ plan: TrainingPlan) {
        store.choose(plan)
        path = []
    }

    func explain(exerciseID: String) {
        guard let exercise = plan.exercises.first(where: { $0.id == exerciseID }) else { return }
        path.append(.explanation(exercise))
    }

    /// Starts a new workout, or continues the unfinished one.
    func startWorkout() {
        var session = store.unfinishedSession
        let workout = TrainingViewModel(plan: session?.plan ?? plan, progress: session?.progress ?? WorkoutProgress())
        workout.onChange = { [store, unowned workout] in
            // Nothing is saved until the user has done something.
            guard session != nil || workout.hasProgress else { return }
            let current = session ?? store.startSession(workout.plan)
            session = current
            store.save(workout.progress, in: current)
        }
        self.workout = workout
        isWorkoutPresented = true
    }

    /// The user left early. Home shows "resume", or stays on the plan if nothing was done.
    func leaveWorkout() {
        guard let workout, workout.hasProgress else {
            isWorkoutPresented = false
            return
        }
        workout.onChange()
        closeWorkout()
    }

    /// Everything is already saved when the summary opens.
    func finishWorkout() { closeWorkout() }

    private func closeWorkout() {
        isWorkoutPresented = false
        path = []
    }
}
