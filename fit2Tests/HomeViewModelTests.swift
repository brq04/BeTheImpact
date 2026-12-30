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
        #expect(home.rows.map(\.title) == ["سكوات", "تمرين الضغط", "لانجز"])

        home.cardButtonTapped()
        #expect(home.path == [.plan])
        #expect(!home.isWorkoutPresented)
    }

    @Test func aKnownPlanStartsWithOneTap() {
        let store = DataStore.preview(workout: TrainingViewModel.preview(.summary).progress)
        store.refreshToday(tomorrow)
        let home = HomeViewModel(store: store)
        #expect(home.state == .ready)
        #expect(home.planButtonTitle == "ابدأ التمرين")

        home.cardButtonTapped()
        #expect(home.isWorkoutPresented)
        #expect(home.workout?.state == .positioning)
    }

    @Test func theExplanationJustReadDoesNotOpenAgain() throws {
        let home = HomeViewModel(store: .preview())
        home.explain(exerciseID: "squat")
        #expect(home.path == [.explanation(.squat)])

        home.startWorkout(afterReading: .squat)
        #expect(home.isWorkoutPresented)
        #expect(home.workout?.state == .positioning)
    }

    @Test func readingALaterExerciseStillExplainsTheFirst() {
        let home = HomeViewModel(store: .preview())
        home.startWorkout(afterReading: .lunge)
        #expect(home.workout?.exercise == .squat)
        #expect(home.workout?.state == .learning)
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

        home.startWorkout()
        #expect(home.workout?.repsDone == 0)
    }

    @Test func changingThePlanDropsTheUnfinishedWorkout() {
        let store = DataStore.preview(workout: WorkoutProgress(repsDone: 5))
        #expect(store.unfinishedSession != nil)

        store.choose(.upperBody)
        #expect(store.unfinishedSession == nil)
    }

    // MARK: - Skipping

    @Test func skippingEveryExerciseIsNotAWorkout() throws {
        let store = DataStore.preview()
        let home = HomeViewModel(store: store)
        home.startWorkout()
        let workout = try #require(home.workout)
        while workout.state != .summary {
            workout.skipExercise()
            workout.continueAfterSkip()
        }
        workout.onChange()              // once more, after everything was dropped
        home.finishWorkout()

        #expect(home.state == .ready)
        #expect(store.sessions.isEmpty)
        #expect(store.totals.workouts == 0)
    }

    @Test func skippingOneExerciseStillCounts() throws {
        let store = DataStore.preview()
        let home = HomeViewModel(store: store)
        home.startWorkout()
        let workout = try #require(home.workout)
        workout.skipExercise()
        workout.continueAfterSkip()
        workout.startPositioning()
        workout.positionReady()
        workout.countRep()
        workout.skipExercise()
        workout.continueAfterSkip()
        workout.skipExercise()
        workout.continueAfterSkip()
        home.finishWorkout()

        #expect(home.state == .done)
        #expect(home.rows.map(\.status) == [.skipped, .done, .skipped])
    }

    // MARK: - The card and the lines under it

    @Test func withoutAPlanTheLinesAreThePlans() throws {
        let home = HomeViewModel(store: .emptyPreview)
        #expect(home.rows.map(\.id) == ["fullBody", "lowerBody", "upperBody"])

        home.rowTapped(try #require(home.rows.last))
        #expect(home.path == [.planPicker(.upperBody)])
    }

    @Test func finishingShowsTheScore() {
        let home = HomeViewModel.preview(.done)
        #expect(home.card.title == "أحسنت، نورة")
        #expect(home.card.summary?.totalReps == 96)
        #expect(home.card.summary?.correctReps == 87)       // one mistake in every set
        #expect(home.card.buttonTitle == "كرّر التمرين")
        #expect(home.rows[0].detail == "33 من 36 عدّة")
        #expect(home.rows.allSatisfy { $0.status == .done })
    }

    @Test func aPlanChosenAfterFinishingSaysWhatWillStart() {
        let home = HomeViewModel.preview(.done)
        home.choosePlan(.lowerBody)
        #expect(home.state == .done)
        #expect(home.card.summary == nil)
        #expect(home.card.lines == ["خطتك الآن:", "الجزء السفلي"])
        #expect(home.card.buttonTitle == "ابدأ الجزء السفلي")
        #expect(home.rows.allSatisfy { $0.status == .upcoming })
    }

    @Test func leavingEarlyShowsWhereTheUserStopped() {
        let sets = [SetResult(exerciseID: "squat", setNumber: 1, counted: 12, correct: 11)]
        let progress = WorkoutProgress(exerciseIndex: 1, setNumber: 2, sets: sets, skippedIDs: [])
        let home = HomeViewModel(store: .preview(workout: progress))
        #expect(home.card.title == "تمرين الضغط")
        #expect(home.card.lines == ["المجموعة 2 من 3"])
        #expect(home.rows.map(\.status) == [.done, .here, .upcoming])
        #expect(home.rows[1].detail == "أنهيت مجموعة من 3")
    }

    @Test func aUserWithoutANameIsNotCalledByAnEmptyOne() {
        let store = DataStore.preview(workout: TrainingViewModel.preview(.summary).progress)
        store.rename("  ")
        #expect(HomeViewModel(store: store).card.title == "أحسنت")
    }

    // MARK: - Profile

    @Test func theProfileCardAddsUpEveryWorkout() {
        let store = DataStore.preview(workout: WorkoutProgress(
            sets: [SetResult(exerciseID: "squat", setNumber: 1, counted: 12, correct: 10)], seconds: 600, isFinished: true))
        #expect(store.totals == ProfileTotals(workouts: 1, correctReps: 10, minutes: 10))
    }

    // MARK: - Watch

    @Test func theWatchShowsTodaysExerciseWhileNoWorkoutIsOpen() {
        let home = HomeViewModel(store: .preview())
        let snapshot = home.idleWatchSnapshot
        #expect(snapshot.exerciseName == home.plan.exercises[0].name)
        #expect(snapshot.totalSets == home.plan.exercises[0].sets)
    }

    @Test func startOnTheWatchStartsTodaysWorkout() {
        let store = DataStore.preview(workout: TrainingViewModel.preview(.summary).progress)
        store.refreshToday(tomorrow)
        let home = HomeViewModel(store: store)

        home.watchCommandWhileIdle(.start)

        #expect(home.isWorkoutPresented)
    }

    @Test func otherWatchButtonsDoNothingWhileNoWorkoutIsOpen() {
        let home = HomeViewModel(store: .preview())
        home.watchCommandWhileIdle(.end)
        #expect(!home.isWorkoutPresented)
        let empty = HomeViewModel(store: .emptyPreview)
        empty.watchCommandWhileIdle(.start)
        #expect(!empty.isWorkoutPresented)
    }
}
