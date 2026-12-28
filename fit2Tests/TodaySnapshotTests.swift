import Foundation
import Testing
@testable import fit2

/// What the Home Screen widget is told.
@MainActor
struct TodaySnapshotTests {
    @Test func withoutAPlanThereIsNoTime() {
        #expect(DataStore.preview(plan: nil).todaySnapshot == TodaySnapshot())
    }

    @Test func beforeTheWorkoutItSaysHowLong() {
        let snapshot = DataStore.preview().todaySnapshot
        #expect(snapshot.duration == TrainingPlan.fullBody.minutes.counted(.minute))
        #expect(!snapshot.isDone(on: .now))
    }

    @Test func anUnfinishedWorkoutIsNotDone() {
        let store = DataStore.preview(workout: TrainingViewModel.preview(.paused).progress)
        #expect(store.todaySnapshot.finishedAt == nil)
    }

    @Test func afterTheWorkoutItIsDoneUntilMidnight() throws {
        let progress = TrainingViewModel.preview(.summary).progress
        let snapshot = DataStore.preview(workout: progress).todaySnapshot
        let correct = WorkoutSummary(plan: .fullBody, progress: progress).correctReps
        #expect(snapshot.result == correct.counted(.correctRep))
        let finished = try #require(snapshot.finishedAt)
        let tomorrow = try #require(Calendar.current.date(byAdding: .day, value: 1, to: finished))
        #expect(snapshot.isDone(on: finished))
        #expect(!snapshot.isDone(on: tomorrow))
    }
}
