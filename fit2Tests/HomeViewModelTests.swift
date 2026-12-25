import Foundation
import Testing
@testable import fit2

/// Home, and what is saved between two workouts. Nothing here touches the real data.
@MainActor
struct HomeViewModelTests {
    private let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now

    @Test func firstLaunchAsksForAPlan() {
        let home = HomeViewModel(store: .emptyPreview)
        #expect(home.state == .noPlan)

        home.choosePlan(.lowerBody)
        #expect(home.state == .ready)
        #expect(home.plan == .lowerBody)
        #expect(home.path == [.plan])       // straight to today's list, not back to Home
    }

    // MARK: - Starting

    @Test func aNewPlanOpensItsListFirst() {
        let home = HomeViewModel(store: .preview())
        #expect(home.card.secondButtonTitle == nil)

        home.cardButtonTapped()
        #expect(home.path == [.plan])
        #expect(!home.isWorkoutPresented)
    }

    @Test func aKnownPlanStartsWithOneTap() {
        let store = DataStore.preview(workout: TrainingViewModel.preview(.summary).progress)
        store.refreshToday(tomorrow)
        let home = HomeViewModel(store: store)
        #expect(home.state == .ready)
        #expect(home.card.secondButtonTitle == "تمارين اليوم")
        #expect(home.planButtonTitle == "ابدأ التمرين")

        home.cardButtonTapped()
        #expect(home.isWorkoutPresented)
        #expect(home.workout?.state == .positioning)
    }

    // MARK: - Leaving

    @Test func openingAWorkoutSavesNothing() {
        let store = DataStore.preview()
        let home = HomeViewModel(store: store)
        home.startWorkout()
        home.leaveWorkout()
        #expect(home.state == .ready)
        #expect(store.sessions.isEmpty)
    }

    @Test func leavingEarlyCanBeContinued() throws {
        let home = HomeViewModel(store: .preview())
        home.startWorkout()
        let workout = try #require(home.workout)
        workout.startPositioning()
        workout.positionReady()
        workout.countRep()
        workout.countRep()
        home.leaveWorkout()
        #expect(home.state == .inProgress)

        home.cardButtonTapped()
        #expect(home.workout?.repsDone == 2)
        #expect(home.workout?.state == .positioning)
    }

    @Test func aWorkoutFromAnotherDayDoesNotHoldUpToday() {
        let store = DataStore.preview(workout: TrainingViewModel.preview(.paused).progress)
        let home = HomeViewModel(store: store)
        #expect(home.state == .inProgress)

        store.refreshToday(tomorrow)
        #expect(home.state == .ready)
        #expect(home.activity.sets == 0)

        home.startWorkout()
        #expect(home.workout?.repsDone == 0)
    }

    @Test func changingThePlanDropsTheUnfinishedWorkout() {
        let store = DataStore.preview(workout: WorkoutProgress(repsDone: 5))
        #expect(store.unfinishedSession != nil)

        store.choose(.upperBody)
        #expect(store.unfinishedSession == nil)
    }

    // MARK: - Activity

    @Test func finishingFillsTheRing() {
        let home = HomeViewModel.preview(.done)
        #expect(home.state == .done)
        #expect(home.activity.sets == 9)
        #expect(home.activity.setsProgress == 1)
        #expect(home.activitySummary.contains("المجموعات 9 من 9"))
        #expect(!home.activitySummary.contains("السعرات"))      // hidden until Health is connected
    }

    @Test func onlyFullSetsAreCounted() {
        let sets = [SetResult(exerciseID: "squat", setNumber: 1, counted: 12, correct: 11),
                    SetResult(exerciseID: "squat", setNumber: 2, counted: 5, correct: 5)]
        let home = HomeViewModel(store: .preview(workout: WorkoutProgress(exerciseIndex: 1, sets: sets)))
        #expect(home.activity.sets == 1)
        #expect(home.activity.accuracy == 94)
    }
}
