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
    var secondButtonTitle: String?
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

    /// The user has not trained any of its exercises yet, so today's list opens before the workout.
    private var isPlanNew: Bool { store.knownExerciseIDs.isDisjoint(with: plan.exercises.map(\.id)) }

    // MARK: - Card

    var card: HomeCardContent {
        switch state {
        case .noPlan:
            HomeCardContent(eyebrow: String(localized: "لا خطة لديك بعد"), isSuccess: false, title: String(localized: "اختر خطتك"),
                            detail: String(localized: "ثلاث خطط جاهزة. اختر ما يناسبك."),
                            buttonTitle: String(localized: "اختر خطتك"), buttonSymbol: "plus",
                            isPrimaryButton: true, exercisesDone: 0, exercisesTotal: 0)
        case .ready:
            HomeCardContent(eyebrow: String(localized: "تمرين اليوم"), isSuccess: false, title: plan.title, detail: plan.detail,
                            buttonTitle: String(localized: "ابدأ التمرين"), buttonSymbol: "bolt.fill",
                            isPrimaryButton: true, secondButtonTitle: isPlanNew ? nil : String(localized: "تمارين اليوم"),
                            exercisesDone: 0, exercisesTotal: plan.exercises.count)
        case .inProgress:
            HomeCardContent(eyebrow: String(localized: "توقّفت في المنتصف"), isSuccess: false, title: plan.title,
                            detail: store.unfinishedSession?.positionText ?? "",
                            buttonTitle: String(localized: "استأنف التمرين"), buttonSymbol: "play.fill",
                            isPrimaryButton: true, exercisesDone: store.unfinishedSession?.exerciseIndex ?? 0,
                            exercisesTotal: plan.exercises.count)
        case .done:
            HomeCardContent(eyebrow: String(localized: "أنهيت تمرين اليوم"), isSuccess: true, title: String(localized: "أحسنت"),
                            detail: String(localized: "استرح اليوم، أو كرّره إن أردت."),
                            buttonTitle: String(localized: "كرّر التمرين"), buttonSymbol: "arrow.counterclockwise",
                            isPrimaryButton: false, exercisesDone: plan.exercises.count,
                            exercisesTotal: plan.exercises.count)
        }
    }

    /// "3 تمارين" before starting, "1 من 3 تمارين" after.
    var progressText: String {
        let content = card
        return content.exercisesDone == 0
            ? content.exercisesTotal.counted(.exercise)
            : String(localized: "\(content.exercisesDone.arabic) من \(content.exercisesTotal.counted(.exercise))")
    }

    // MARK: - Activity

    var activity: TodayActivity {
        let today = switch state {
        case .inProgress: store.unfinishedSession?.summary
        case .done: store.sessionFinishedToday?.summary
        default: nil as WorkoutSummary?
        }
        return TodayActivity(sets: today?.setsDone ?? 0, setsGoal: plan.sets,
                             calories: nil, caloriesGoal: 300,
                             accuracy: today.flatMap { $0.totalReps > 0 ? $0.accuracy : nil })
    }

    var accuracyText: String { activity.accuracy.map { "\($0.arabic)%" } ?? "—" }

    /// One sentence for VoiceOver.
    var activitySummary: String {
        var parts = [String(localized: "نشاطك اليوم"),
                     String(localized: "المجموعات \(activity.sets.arabic) من \(activity.setsGoal.arabic)")]
        if let calories = activity.calories {
            parts.append(String(localized: "السعرات \(calories.arabic) من \(activity.caloriesGoal.arabic)"))
        }
        if let accuracy = activity.accuracy {
            parts.append(String(localized: "العدّات الصحيحة \(accuracy.arabic) بالمئة"))
        }
        return parts.joined(separator: Locale.appIsArabic ? "، " : ", ")
    }

    // MARK: - Plan

    var todayPlan: TodayPlan {
        TodayPlan(plan: plan, exercises: plan.exercises.map {
            PlanExercise(id: $0.id, name: $0.name, detail: $0.detail, picture: $0.picture, status: .upcoming)
        })
    }

    /// The first button of the plan: "التالي: شرح سكوات", or "ابدأ التمرين" when the user knows the exercise.
    var planButtonTitle: String {
        let first = plan.exercises[0]
        return store.knownExerciseIDs.contains(first.id) ? String(localized: "ابدأ التمرين") : String(localized: "التالي: شرح \(first.name)")
    }

    // MARK: - Actions

    func cardButtonTapped() {
        switch state {
        case .noPlan: path = [.planPicker]
        case .ready, .done: if isPlanNew { openPlan() } else { startWorkout() }
        case .inProgress: startWorkout()
        }
    }

    func openPlan() { path = [.plan] }

    /// Today's list opens right away, so the user does not go back to Home first.
    func choosePlan(_ plan: TrainingPlan) {
        store.choose(plan)
        openPlan()
    }

    /// The app came back, maybe on another day.
    func refreshToday() { store.refreshToday() }

    func explain(exerciseID: String) {
        guard let exercise = plan.exercises.first(where: { $0.id == exerciseID }) else { return }
        path.append(.explanation(exercise))
    }

    /// Starts a new workout, or continues the unfinished one.
    func startWorkout() {
        var session = store.unfinishedSession
        let workout = TrainingViewModel(plan: session?.plan ?? plan, progress: session?.progress ?? WorkoutProgress(),
                                        knownExerciseIDs: store.knownExerciseIDs)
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
