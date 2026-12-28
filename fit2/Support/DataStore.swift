import Foundation
import Observation
import SwiftData

/// The only file that reads and writes SwiftData. Everything stays on the device.
@Observable
final class DataStore {
    let profile: UserProfile
    private(set) var sessions: [WorkoutSession]     // newest first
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

    /// Changing the plan drops the unfinished workout of the old one.
    func choose(_ plan: TrainingPlan) {
        if let unfinishedSession, unfinishedSession.plan != plan {
            delete(unfinishedSession)
        }
        profile.plan = plan
        save()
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
            return try ModelContainer(for: UserProfile.self, WorkoutSession.self, SetLog.self,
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
        store.profile.plan = plan
        if let plan, let workout {
            store.save(workout, in: store.startSession(plan))
        }
        return store
    }

    /// A user who just opened the app.
    static var emptyPreview: DataStore { DataStore(isPreview: true) }
}
