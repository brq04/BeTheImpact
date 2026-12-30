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
}

/// One line under the card: an exercise, or a plan when the user has none yet.
struct HomeRow: Identifiable {
    enum Status {
        case upcoming
        case here       // the user stopped in the middle of it
        case done
        case skipped
    }

    let id: String
    let title: String
    let detail: String
    let spokenDetail: String
    let picture: ExercisePicture
    var status: Status = .upcoming
}

@Observable
final class HomeViewModel {
    // Navigation
    var path: [HomeRoute] = []
    var isWorkoutPresented = false

    /// The workout on the screen.
    private(set) var workout: TrainingViewModel?

    let store: DataStore

    init(store: DataStore) {
        self.store = store
    }

    var state: HomeState {
        if store.currentPlan == nil { return .noPlan }
        if store.unfinishedSession != nil { return .inProgress }
        if store.sessionFinishedToday != nil { return .done }
        return .ready
    }

    var plan: TrainingPlan { store.currentPlan ?? .fullBody }

    /// The user has not trained any of its exercises yet, so today's list opens before the workout.
    private var isPlanNew: Bool { store.knownExerciseIDs.isDisjoint(with: plan.exercises.map(\.id)) }

    // MARK: - Card

    var card: HomeCardContent {
        switch state {
        case .noPlan:
            HomeCardContent(state: state, title: String(localized: "اختر خطتك"),
                            lines: [String(localized: "3 خطط جاهزة"), String(localized: "أو أنشئ خطتك")],
                            buttonTitle: String(localized: "اختر خطتك"),
                            picture: TrainingExercise.shoulderPress.picture.end)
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

    // MARK: - Lines under the card

    var rows: [HomeRow] {
        switch state {
        case .noPlan:
            store.plans.map {
                HomeRow(id: $0.id, title: $0.title, detail: $0.equipment, spokenDetail: $0.equipment, picture: $0.cover.picture)
            }
        case .ready:
            plan.exercises.map(upcomingRow)
        case .inProgress:
            plan.exercises.enumerated().map { index, exercise in
                guard let progress = store.unfinishedSession?.progress, index <= progress.exerciseIndex else {
                    return upcomingRow(exercise)
                }
                return index < progress.exerciseIndex
                    ? resultRow(exercise, of: WorkoutSummary(plan: plan, progress: progress))
                    : hereRow(exercise, finishedSets: progress.finishedSetsText)
            }
        case .done:
            if let summary = store.sessionFinishedToday?.summary, !isPlanChangedToday {
                plan.exercises.map { resultRow($0, of: summary) }
            } else {
                plan.exercises.map(upcomingRow)
            }
        }
    }

    private func upcomingRow(_ exercise: TrainingExercise) -> HomeRow {
        HomeRow(id: exercise.id, title: exercise.name, detail: exercise.detail, spokenDetail: exercise.spokenDetail,
                picture: exercise.picture)
    }

    private func hereRow(_ exercise: TrainingExercise, finishedSets: String?) -> HomeRow {
        var row = upcomingRow(exercise)
        if let finishedSets {
            let text = String(localized: "\(finishedSets) من \(exercise.sets.arabic)")
            row = HomeRow(id: exercise.id, title: exercise.name, detail: text, spokenDetail: text, picture: exercise.picture)
        }
        row.status = .here
        return row
    }

    private func resultRow(_ exercise: TrainingExercise, of summary: WorkoutSummary) -> HomeRow {
        guard let result = summary.results.first(where: { $0.id == exercise.id }), result.counted > 0 else {
            var row = upcomingRow(exercise)
            row.status = .skipped
            return row
        }
        return HomeRow(id: exercise.id, title: exercise.name, detail: result.spokenScore, spokenDetail: result.spokenScore,
                       picture: exercise.picture, status: .done)
    }

    // MARK: - Plan

    var todayPlan: TodayPlan {
        TodayPlan(plan: plan, exercises: plan.exercises.map {
            PlanExercise(id: $0.id, name: $0.name, sets: $0.sets, reps: $0.target, picture: $0.picture, status: .upcoming)
        })
    }

    /// The first button of the plan: "التالي: شرح سكوات", or "ابدأ التمرين" when the user knows the exercise.
    var planButtonTitle: String {
        let first = plan.exercises[0]
        return store.knownExerciseIDs.contains(first.id)
            ? String(localized: "ابدأ التمرين")
            : String(localized: "التالي: شرح \(first.name)")
    }

    // MARK: - Actions

    func cardButtonTapped() {
        switch state {
        case .noPlan: path = [.planPicker(nil)]
        case .ready, .done: if isPlanNew { openPlan() } else { startWorkout() }
        case .inProgress: startWorkout()
        }
    }

    /// A line under the card: the explanation of that exercise, or that plan already marked.
    func rowTapped(_ row: HomeRow) {
        if state == .noPlan {
            path = [.planPicker(store.plan(withID: row.id))]
        } else {
            explain(exerciseID: row.id)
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
