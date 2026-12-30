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
    case planPicker(TrainingPlan?)          // the plan the user tapped, already marked
    case plan
    case explanation(TrainingExercise)
}

/// Everything the top card needs to draw itself.
struct HomeCardContent {
    let state: HomeState
    var eyebrow: String?
    let title: String
    var shortTitle: String?         // without the name, when the name is too long for the card
    var lines: [String] = []
    var summary: WorkoutSummary?    // the big number
    let buttonTitle: String
    var picture: String?            // without one, the card shows the app's kettlebell

    /// The plan can be changed from the card once there is one.
    var canEditPlan: Bool { state != .noPlan }

    /// One sentence for VoiceOver: "تمرين اليوم. كامل الجسم. نحو 15 دقيقة. بدون أدوات"
    var spokenText: String {
        ([eyebrow, title] + lines + [summary?.spokenScore]).compactMap { $0 }.joined(separator: ". ")
    }
}

/// One line under the card: today's exercises, or another plan when the user has none yet.
struct HomeRow: Identifiable {
    let id: String
    let title: String
    let detail: String
    let picture: ExercisePicture
}

@Observable
final class HomeViewModel {
    // Navigation
    var path: [HomeRoute] = []
    var isWorkoutPresented = false

    /// The workout on the screen.
    private(set) var workout: TrainingViewModel?

    let store: DataStore

    private let healthReader: HealthReading
    private var health: WorkoutHealth?
    private var healthRequests = 0
    /// The user can be asked for Health. After that the numbers show, or nothing does.
    private(set) var canAddHealth = false

    init(store: DataStore, healthReader: HealthReading = HealthReader()) {
        self.store = store
        self.healthReader = healthReader
    }

    var state: HomeState {
        if store.currentPlan == nil { return .noPlan }
        if store.unfinishedSession != nil { return .inProgress }
        if store.sessionFinishedToday != nil { return .done }
        return .ready
    }

    var plan: TrainingPlan { store.currentPlan ?? suggestedPlan }

    /// For a user without a plan: the only ready one that needs no equipment.
    private let suggestedPlan = TrainingPlan.fullBody

    /// The user has not trained any of its exercises yet, so today's list opens before the workout.
    private var isPlanNew: Bool { store.knownExerciseIDs.isDisjoint(with: plan.exercises.map(\.id)) }

    // MARK: - Card

    var card: HomeCardContent {
        switch state {
        case .noPlan:
            HomeCardContent(state: state, eyebrow: String(localized: "مقترحة للبداية"), title: suggestedPlan.title,
                            lines: [suggestedPlan.durationText, suggestedPlan.equipment],
                            buttonTitle: String(localized: "ابدأ بهذه الخطة"),
                            picture: suggestedPlan.exercises[0].picture.thumbnail)
        case .ready:
            HomeCardContent(state: state, eyebrow: String(localized: "تمرين اليوم"), title: plan.title,
                            lines: [plan.durationText, plan.equipment],
                            buttonTitle: String(localized: "ابدأ التمرين"), picture: plan.exercises[0].picture.thumbnail)
        case .inProgress:
            HomeCardContent(state: state, eyebrow: String(localized: "توقّفت هنا"), title: currentExercise.name,
                            lines: [String(localized: "المجموعة \(currentSet.arabic) من \(currentExercise.sets.arabic)")],
                            buttonTitle: String(localized: "تابع التمرين"), picture: currentExercise.picture.thumbnail)
        case .done:
            HomeCardContent(state: state, eyebrow: String(localized: "أنهيت تمرين اليوم"),
                            title: wellDone, shortTitle: String(localized: "أحسنت"),
                            lines: isPlanChangedToday ? [String(localized: "خطتك الآن:"), plan.title] : [],
                            summary: isPlanChangedToday ? nil : store.sessionFinishedToday?.summary,
                            buttonTitle: isPlanChangedToday
                                ? String(localized: "ابدأ \(plan.title)")
                                : String(localized: "كرّر التمرين"))
        }
    }

    private var wellDone: String {
        let name = store.profile.name
        return name.isEmpty ? String(localized: "أحسنت") : String(localized: "أحسنت، \(name)")
    }

    /// The user finished today, then chose another plan. The button starts the new one, so the card says which.
    private var isPlanChangedToday: Bool {
        store.sessionFinishedToday.map { $0.plan.id != plan.id || $0.plan.exercises != plan.exercises } ?? false
    }

    private var currentExercise: TrainingExercise {
        plan.exercises[min(store.unfinishedSession?.exerciseIndex ?? 0, plan.exercises.count - 1)]
    }

    private var currentSet: Int { store.unfinishedSession?.setNumber ?? 1 }

    // MARK: - Under the card

    /// Today's sets and correct reps. `nil` until the user chooses a plan.
    var activity: TodayActivity? {
        switch state {
        case .noPlan: nil
        case .ready: TodayActivity(notStarted: plan)
        case .inProgress, .done: shownSession.map {
            var activity = TodayActivity($0.summary)
            activity.health = health
            return activity
        }
        }
    }

    /// The workout Home talks about: the one the user stopped, or the one finished today.
    private var shownSession: WorkoutSession? { store.unfinishedSession ?? store.sessionFinishedToday }

    /// The heading over the lines. Today's exercises need none.
    var rowsTitle: String? { state == .noPlan ? String(localized: "خطط أخرى") : nil }

    var rows: [HomeRow] {
        guard state == .noPlan else {
            return [HomeRow(id: plan.id, title: String(localized: "تمارين اليوم"), detail: plan.exercisesText,
                            picture: plan.cover.picture)]
        }
        let others = store.plans.filter { $0 != suggestedPlan }        // that one is on the card
        return (others.filter(\.isCustom) + others.filter { !$0.isCustom })      // the user's own plans first
            .map { HomeRow(id: $0.id, title: $0.title, detail: $0.equipment, picture: $0.cover.picture) }
    }

    // MARK: - Plan

    /// Today's exercises, and where each one stands.
    var todayPlan: TodayPlan {
        let exercises = switch state {
        case .noPlan, .ready: plan.exercises.map { planExercise($0) }
        case .inProgress: exercisesInProgress
        case .done: isPlanChangedToday ? plan.exercises.map { planExercise($0) } : finishedExercises
        }
        return TodayPlan(plan: plan, exercises: exercises)
    }

    private var exercisesInProgress: [PlanExercise] {
        guard let session = store.unfinishedSession else { return [] }
        return plan.exercises.enumerated().map { index, exercise in
            if index < session.exerciseIndex { return result(of: exercise, in: session.summary) }
            if index > session.exerciseIndex { return planExercise(exercise) }
            let finishedSets = session.progress.finishedSetsText
            return planExercise(exercise, status: .here,
                                progress: finishedSets.map { String(localized: "\($0) من \(exercise.sets.arabic)") })
        }
    }

    private var finishedExercises: [PlanExercise] {
        guard let summary = store.sessionFinishedToday?.summary else { return [] }
        return plan.exercises.map { result(of: $0, in: summary) }
    }

    /// "33 من 36 عدّة" for an exercise the user did. Without any rep, it was skipped.
    private func result(of exercise: TrainingExercise, in summary: WorkoutSummary) -> PlanExercise {
        guard let result = summary.results.first(where: { $0.id == exercise.id }), result.counted > 0 else {
            return planExercise(exercise, status: .skipped)
        }
        return planExercise(exercise, status: .done, progress: result.spokenScore)
    }

    private func planExercise(_ exercise: TrainingExercise, status: PlanExercise.Status = .upcoming,
                              progress: String? = nil) -> PlanExercise {
        PlanExercise(id: exercise.id, name: exercise.name, sets: exercise.sets, reps: exercise.target,
                     progress: progress, picture: exercise.picture, status: status)
    }

    /// The button of the plan: "التالي: شرح سكوات", or "ابدأ التمرين" when the user knows the exercise.
    /// In the middle of a workout, or after it, it says the same as the card.
    var planButtonTitle: String {
        if state == .inProgress || (state == .done && !isPlanChangedToday) { return card.buttonTitle }
        let first = plan.exercises[0]
        return store.knownExerciseIDs.contains(first.id)
            ? String(localized: "ابدأ التمرين")
            : String(localized: "التالي: شرح \(first.name)")
    }

    // MARK: - Health

    /// Health is read again when this changes: another workout, more reps, or the user's answer.
    struct HealthQuery: Equatable {
        let period: DateInterval?
        let requests: Int
    }

    var healthQuery: HealthQuery {
        let period = state == .noPlan ? nil : shownSession.map {
            DateInterval(start: $0.startedAt, end: max($0.startedAt, $0.finishedAt ?? $0.updatedAt))
        }
        return HealthQuery(period: period, requests: healthRequests)
    }

    /// Runs while Home is open, so the numbers show as soon as the watch sends them.
    func followHealth() async {
        health = nil
        canAddHealth = await healthReader.canAsk()
        guard let period = healthQuery.period else { return }
        await healthReader.follow(period) { health = $0 }
    }

    func addHealth() async {
        await healthReader.ask()
        healthRequests += 1
    }

    // MARK: - Actions

    func cardButtonTapped() {
        switch state {
        case .noPlan: choosePlan(suggestedPlan)
        case .ready, .done: if isPlanNew { openPlan() } else { startWorkout() }
        case .inProgress: startWorkout()
        }
    }

    /// A line under the card: today's exercises, or that plan already marked.
    func rowTapped(_ row: HomeRow) {
        if state == .noPlan {
            path = [.planPicker(store.plan(withID: row.id))]
        } else {
            openPlan()
        }
    }

    func openPlan() { path = [.plan] }

    // MARK: - Watch while no workout is open

    /// The watch shows today's exercise, and its "start" button starts the workout on the phone.
    func connectWatch() {
        let connector = PhoneWatchConnector.shared
        connector.idleSnapshot = { [weak self] in self?.idleWatchSnapshot ?? SessionSnapshot() }
        connector.onIdleCommand = { [weak self] command in self?.watchCommandWhileIdle(command) }
        publishIdleToWatch()
    }

    func publishIdleToWatch() {
        PhoneWatchConnector.shared.send(idleWatchSnapshot)
    }

    var idleWatchSnapshot: SessionSnapshot {
        var snapshot = SessionSnapshot()
        guard state != .noPlan else {
            snapshot.exerciseName = String(localized: "اختر خطتك من الجوال")
            return snapshot
        }
        let exercise = currentExercise
        snapshot.exerciseName = exercise.name
        snapshot.repsPerSet = exercise.target
        snapshot.totalSets = exercise.sets
        return snapshot
    }

    func watchCommandWhileIdle(_ command: WatchCommand) {
        guard command == .start, state != .noPlan, !isWorkoutPresented else { return }
        startWorkout()
    }

    /// The list of plans, with the current one marked.
    func editPlan() { path = [.planPicker(store.currentPlan)] }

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
    /// The explanation the user has just read does not open again.
    func startWorkout(afterReading exercise: TrainingExercise? = nil) {
        var session = store.unfinishedSession
        let known = store.knownExerciseIDs.union([exercise?.id].compactMap { $0 })
        let workout = TrainingViewModel(plan: session?.plan ?? plan, progress: session?.progress ?? WorkoutProgress(),
                                        knownExerciseIDs: known)
        workout.onChange = { [store, unowned workout] in
            let progress = workout.progress
            // Skipping every exercise is not a workout: today starts again as if nothing happened.
            if progress.isFinished && progress.sets.isEmpty {
                if let started = session { store.delete(started) }
                session = nil
                return
            }
            // Nothing is saved until the user has done something.
            guard session != nil || progress.hasStarted else { return }
            let current = session ?? store.startSession(workout.plan)
            session = current
            store.save(progress, in: current)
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
