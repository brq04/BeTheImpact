import Testing
@testable import fit2

/// Home, and what is saved between two workouts. Nothing here touches the real data.
@MainActor
struct HomeViewModelTests {
    @Test func firstLaunchAsksForAPlan() {
        let home = HomeViewModel(store: .emptyPreview)
        #expect(home.state == .noPlan)

        home.choosePlan(.lowerBody)
        #expect(home.state == .ready)
        #expect(home.plan == .lowerBody)
    }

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

    @Test func changingThePlanDropsTheUnfinishedWorkout() {
        let store = DataStore.preview(workout: WorkoutProgress(repsDone: 5))
        #expect(store.unfinishedSession != nil)

        store.choose(.upperBody)
        #expect(store.unfinishedSession == nil)
    }

    @Test func finishingFillsTheRing() {
        let home = HomeViewModel.preview(.done)
        #expect(home.state == .done)
        #expect(home.activity.minutesProgress == 1)
        #expect(!home.activitySummary.contains("السعرات"))      // hidden until Health is connected
    }
}
