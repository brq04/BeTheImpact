import Foundation
import Observation
import SwiftData

/// The only file that reads and writes SwiftData. Everything stays on the device.
@Observable
final class DataStore {
    let profile: UserProfile
    private(set) var sessions: [WorkoutSession]     // newest first
    private(set) var customPlans: [CustomPlan]      // oldest first
    private var today = Date.now

    let isPreview: Bool             // in memory only: previews and tests
    private let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    init(isPreview: Bool = false) {
        self.isPreview = isPreview
        container = Self.makeContainer(inMemory: isPreview)
        let context = container.mainContext

        let saved = (try? context.fetch(FetchDescriptor<WorkoutSession>())) ?? []
        sessions = saved.sorted { $0.startedAt > $1.startedAt }
        customPlans = (try? context.fetch(FetchDescriptor<CustomPlan>(sortBy: [SortDescriptor(\.createdAt)]))) ?? []

        if let saved = try? context.fetch(FetchDescriptor<UserProfile>()).first {
            profile = saved
        } else {
            profile = UserProfile()
            context.insert(profile)
        }
    }

    // MARK: - Profile

    func rename(_ name: String) {
        profile.name = name.trimmingCharacters(in: .whitespaces)
        save()
    }

    /// The plans the user can choose from: the ready ones, then the ones they made.
    var plans: [TrainingPlan] { TrainingPlan.choices + customPlans.map(\.plan) }

    /// Looks for a plan by id: the ready ones first, then the ones the user made.
    func plan(withID id: String) -> TrainingPlan? {
        _ = volumeRevision      // the screens that show the numbers redraw when the user changes them
        let found = TrainingPlan.allCases.first { $0.id == id } ?? customPlans.first { $0.id == id }?.plan
        return found.map(ExerciseVolume.apply(to:))
    }

    /// Goes up each time the user changes the sets or reps of an exercise.
    private(set) var volumeRevision = 0

    /// Not while a workout is unfinished: its sets and reps stay as they were when it began.
    var canChangeVolume: Bool { unfinishedSession == nil }

    func setVolume(exerciseID: String, sets: Int, reps: Int) {
        guard canChangeVolume else { return }
        ExerciseVolume.save(exerciseID: exerciseID, sets: sets, reps: reps)
        volumeRevision += 1
    }

    func resetVolume(exerciseID: String) {
        guard canChangeVolume else { return }
        ExerciseVolume.reset(exerciseID: exerciseID)
        volumeRevision += 1
    }

    /// The plan the user chose. `nil` until they choose one, or after they delete it.
    var currentPlan: TrainingPlan? { profile.planID.flatMap(plan(withID:)) }

    /// Changing the plan drops the unfinished workout of the old one.
    func choose(_ plan: TrainingPlan) {
        if let unfinishedSession, unfinishedSession.plan != plan { dropUnfinishedWorkout() }
        profile.planID = plan.id
        save()
    }

    // MARK: - Plans the user made

    /// Creates a plan, or changes the one with this id. An empty name becomes "خطتي".
    @discardableResult
    func saveCustomPlan(id: String?, name: String, exerciseIDs: [String]) -> TrainingPlan {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmed.isEmpty ? String(localized: "خطتي") : trimmed
        if let id, let saved = customPlans.first(where: { $0.id == id }) {
            let exercisesChanged = saved.exerciseIDs != exerciseIDs
            saved.name = finalName
            saved.exerciseIDs = exerciseIDs
            if let unfinishedSession, unfinishedSession.planID == id {
                if exercisesChanged {
                    dropUnfinishedWorkout()         // its exercises are not the plan's any more
                } else {
                    unfinishedSession.planName = finalName
                }
            }
            save()
            return saved.plan
        }
        let created = CustomPlan(name: finalName, exerciseIDs: exerciseIDs)
        context.insert(created)
        customPlans.append(created)
        save()
        return created.plan
    }

    func deleteCustomPlan(id: String) {
        guard let saved = customPlans.first(where: { $0.id == id }) else { return }
        if unfinishedSession?.planID == id { dropUnfinishedWorkout() }
        if profile.planID == id { profile.planID = nil }
        customPlans.removeAll { $0 === saved }
        context.delete(saved)
        save()
    }

    private func dropUnfinishedWorkout() {
        guard let unfinishedSession else { return }
        sessions.removeAll { $0 === unfinishedSession }
        context.delete(unfinishedSession)
    }

    var totals: ProfileTotals {
        sessions.filter { $0.finishedAt != nil }.map(\.summary).reduce(into: ProfileTotals()) { totals, summary in
            totals.workouts += 1
            totals.correctReps += summary.correctReps
            totals.minutes += summary.minutes
        }
    }

    // MARK: - Workouts

    /// Only today's. A workout left on another day does not hold up a new one.
    var unfinishedSession: WorkoutSession? {
        sessions.first { $0.finishedAt == nil && isToday($0.updatedAt) }
    }

    var sessionFinishedToday: WorkoutSession? {
        sessions.first { $0.finishedAt.map(isToday) ?? false }
    }

    /// Exercises the user has trained before, so their explanation does not open again on its own.
    var knownExerciseIDs: Set<String> { Set(sessions.flatMap(\.sets).map(\.exerciseID)) }

    /// The app can stay open for days, so it checks the date every time it comes back.
    func refreshToday(_ date: Date = .now) {
        today = date
        updateWidget()
    }

    private func isToday(_ date: Date) -> Bool { Calendar.current.isDate(date, inSameDayAs: today) }

    func startSession(_ plan: TrainingPlan) -> WorkoutSession {
        let session = WorkoutSession(plan: plan)
        context.insert(session)
        sessions.insert(session, at: 0)
        save()
        return session
    }

    /// Forgets a workout, as if it never started.
    func delete(_ session: WorkoutSession) {
        sessions.removeAll { $0 === session }
        context.delete(session)
        save()
    }

    func save(_ progress: WorkoutProgress, in session: WorkoutSession) {
        session.exerciseIndex = progress.exerciseIndex
        session.setNumber = progress.setNumber
        session.repsDone = progress.repsDone
        session.correctInSet = progress.correctInSet
        session.skippedIDs = progress.skippedIDs
        session.corrections = progress.corrections
        session.seconds = progress.seconds
        session.feelingID = progress.feeling?.rawValue
        session.updatedAt = .now
        if progress.isFinished && session.finishedAt == nil { session.finishedAt = .now }

        let saved = session.sets.map(\.result)
        for log in session.sets where !progress.sets.contains(log.result) {
            context.delete(log)         // the user repeated this set
        }
        for result in progress.sets where !saved.contains(result) {
            session.sets.append(SetLog(result))
        }
        save()
    }

    // MARK: - Helpers

    private func save() {
        do {
            try context.save()
        } catch {
            assertionFailure("Could not save: \(error)")
        }
        updateWidget()
    }

    private static func makeContainer(inMemory: Bool) -> ModelContainer {
        do {
            return try ModelContainer(for: UserProfile.self, WorkoutSession.self, SetLog.self, CustomPlan.self,
                                      configurations: ModelConfiguration(isStoredInMemoryOnly: inMemory))
        } catch {
            fatalError("Could not open the saved data: \(error)")
        }
    }
}

// Sample data for previews only. Nothing is saved.
extension DataStore {
    static func preview(plan: TrainingPlan? = .fullBody, workout: WorkoutProgress? = nil) -> DataStore {
        let store = DataStore(isPreview: true)
        store.profile.name = "نورة"
        store.profile.planID = plan?.id
        if let plan, let workout {
            store.save(workout, in: store.startSession(plan))
        }
        return store
    }

    /// A user who just opened the app.
    static var emptyPreview: DataStore { DataStore(isPreview: true) }
}
