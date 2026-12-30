import Foundation
import Testing
@testable import fit2

/// Home, and what is saved between two workouts. Nothing here touches the real data.
@MainActor
struct HomeViewModelTests {
    private let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now

    @Test func firstLaunchSuggestsAPlan() {
        let home = HomeViewModel(store: .emptyPreview)
        #expect(home.state == .noPlan)
        #expect(home.card.spokenText == "مقترحة للبداية. كامل الجسم. نحو 15 دقيقة. بدون أدوات")
        #expect(!home.card.canEditPlan)

        home.cardButtonTapped()
        #expect(home.plan == .fullBody)
        #expect(home.state == .ready)
        #expect(home.path == [.plan])       // straight to today's list, not back to Home
    }

    @Test func anotherPlanCanBeChosenInstead() {
        let home = HomeViewModel(store: .emptyPreview)

        home.choosePlan(.lowerBody)
        #expect(home.state == .ready)
        #expect(home.plan == .lowerBody)
        #expect(home.path == [.plan])       // straight to today's list, not back to Home
    }

    // MARK: - Starting

    @Test func aNewPlanOpensItsListFirst() {
        let home = HomeViewModel(store: .preview())
        #expect(home.todayPlan.exercises.map(\.name) == ["سكوات", "تمرين الضغط", "لانجز"])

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
        #expect(home.todayPlan.exercises.map(\.status) == [.skipped, .done, .skipped])
    }

    // MARK: - The card and the lines under it

    @Test func withoutAPlanTheLinesAreTheOtherPlans() throws {
        let home = HomeViewModel(store: .emptyPreview)
        #expect(home.rowsTitle == "خطط أخرى")
        #expect(home.rows.map(\.id) == ["lowerBody", "upperBody"])      // the suggested one is on the card

        home.rowTapped(try #require(home.rows.last))
        #expect(home.path == [.planPicker(.upperBody)])
    }

    @Test func noTextIsSaidTwiceBeforeChoosingAPlan() {
        let home = HomeViewModel(store: .emptyPreview)
        let texts = [home.card.title, home.card.buttonTitle] + home.rows.map(\.title)
        #expect(Set(texts).count == texts.count)
    }

    // MARK: - Changing the plan

    @Test(arguments: [HomeState.ready, .inProgress, .done])
    func thePlanCanBeChangedFromTheCard(state: HomeState) {
        let home = HomeViewModel.preview(state)
        #expect(home.card.canEditPlan)

        home.editPlan()
        #expect(home.path == [.planPicker(.fullBody)])      // the current one is already marked
    }

    @Test func theCardIsOneSentence() {
        #expect(HomeViewModel.preview(.done).card.spokenText == "أنهيت تمرين اليوم. أحسنت، نورة. 87 عدّة صحيحة من 96")
    }

    @Test func finishingShowsTheScore() {
        let home = HomeViewModel.preview(.done)
        #expect(home.card.title == "أحسنت، نورة")
        #expect(home.card.summary?.totalReps == 96)
        #expect(home.card.summary?.correctReps == 87)       // one mistake in every set
        #expect(home.card.buttonTitle == "كرّر التمرين")
        #expect(home.todayPlan.exercises[0].progress == "33 من 36 عدّة")
        #expect(home.todayPlan.exercises.allSatisfy { $0.status == .done })
        #expect(home.planButtonTitle == "كرّر التمرين")
    }

    @Test func aPlanChosenAfterFinishingSaysWhatWillStart() {
        let home = HomeViewModel.preview(.done)
        home.choosePlan(.lowerBody)
        #expect(home.state == .done)
        #expect(home.card.summary == nil)
        #expect(home.card.lines == ["خطتك الآن:", "الجزء السفلي"])
        #expect(home.card.buttonTitle == "ابدأ الجزء السفلي")
        #expect(home.rows.map(\.detail) == ["سكوات، لانجز، ديدلفت"])
        #expect(home.todayPlan.exercises.allSatisfy { $0.status == .upcoming })
        #expect(home.planButtonTitle == "ابدأ التمرين")
    }

    @Test func leavingEarlyShowsWhereTheUserStopped() {
        let sets = [SetResult(exerciseID: "squat", setNumber: 1, counted: 12, correct: 11)]
        let progress = WorkoutProgress(exerciseIndex: 1, setNumber: 2, sets: sets, skippedIDs: [])
        let home = HomeViewModel(store: .preview(workout: progress))
        #expect(home.card.title == "تمرين الضغط")
        #expect(home.card.lines == ["المجموعة 2 من 3"])
        #expect(home.todayPlan.exercises.map(\.status) == [.done, .here, .upcoming])
        #expect(home.todayPlan.exercises[1].progress == "أنهيت مجموعة من 3")
        #expect(home.planButtonTitle == "تابع التمرين")
    }

    @Test func withAPlanOneLineOpensTodaysExercises() throws {
        let home = HomeViewModel(store: .preview())
        let row = try #require(home.rows.first)
        #expect(home.rows.count == 1)
        #expect(row.title == "تمارين اليوم")
        #expect(row.detail == "سكوات، تمرين الضغط، لانجز")

        home.rowTapped(row)
        #expect(home.path == [.plan])
    }

    // MARK: - Today's activity

    @Test func activityStartsEmpty() {
        #expect(HomeViewModel(store: .emptyPreview).activity == nil)

        let activity = HomeViewModel(store: .preview()).activity
        #expect(activity == TodayActivity(setsDone: 0, sets: 9, accuracy: nil))
        #expect(activity?.accuracyText == "—")
        #expect(activity?.spokenText == "نشاطك اليوم. المجموعات 0 من 9")
    }

    @Test func activityCountsOnlyFinishedSets() {
        let sets = [SetResult(exerciseID: "squat", setNumber: 1, counted: 12, correct: 12),
                    SetResult(exerciseID: "squat", setNumber: 2, counted: 12, correct: 11),
                    SetResult(exerciseID: "squat", setNumber: 3, counted: 6, correct: 6)]     // left before the end
        let progress = WorkoutProgress(exerciseIndex: 1, sets: sets)
        let activity = HomeViewModel(store: .preview(workout: progress)).activity
        #expect(activity?.setsDone == 2)
        #expect(activity?.accuracyText == "97%")
        #expect(activity?.spokenText == "نشاطك اليوم. المجموعات 2 من 9. العدّات الصحيحة 97 بالمئة")
    }

    @Test func activityMatchesTheSummaryAndStaysAfterChangingThePlan() {
        let home = HomeViewModel.preview(.done)
        #expect(home.activity?.setsProgress == 1)
        #expect(home.activity?.accuracyText == "91%")       // 87 of 96

        home.choosePlan(.lowerBody)
        #expect(home.activity?.setsProgress == 1)           // what was done today is still done
    }

    // MARK: - Health

    @Test func burnedCaloriesShowWithTheHeartRate() async {
        let home = HomeViewModel.preview(.done)
        #expect(home.activity?.health == nil)               // nothing until Health answers

        await home.followHealth()
        #expect(home.activity?.health == WorkoutHealth(calories: 84, heartRate: 124))
        #expect(home.activity?.spokenText.hasSuffix("متوسط النبض 124. 84 سعرة") == true)
    }

    @Test(arguments: [0, 0.4])
    func withoutBurnedCaloriesTheNumbersAreHidden(calories: Double) async {
        let reader = SampleHealth(numbers: WorkoutHealth(calories: calories, heartRate: 124))
        let home = HomeViewModel(store: .preview(workout: TrainingViewModel.preview(.summary).progress), healthReader: reader)
        await home.followHealth()
        #expect(home.activity?.health == nil)
        #expect(home.activity?.spokenText == "نشاطك اليوم. المجموعات 9 من 9. العدّات الصحيحة 91 بالمئة")
    }

    @Test func aHeartRateOfZeroIsNotShown() {
        #expect(WorkoutHealth(calories: 12, heartRate: 0)?.heartRate == nil)
        #expect(WorkoutHealth(calories: 12)?.calories == 12)
    }

    @Test func healthIsOfferedOnlyUntilTheUserAnswers() async {
        let asking = HomeViewModel(store: .preview(), healthReader: SampleHealth(isAsked: false))
        await asking.followHealth()
        #expect(asking.canAddHealth)
        #expect(asking.activity?.health == nil)             // no workout yet, so no numbers

        let query = asking.healthQuery
        await asking.addHealth()
        #expect(asking.healthQuery != query)                // Home reads Health again

        let answered = HomeViewModel.preview(.ready)
        await answered.followHealth()
        #expect(!answered.canAddHealth)
    }

    @Test func activityStartsAgainTheNextDay() {
        let store = DataStore.preview(workout: TrainingViewModel.preview(.summary).progress)
        store.refreshToday(tomorrow)
        #expect(HomeViewModel(store: store).activity?.setsDone == 0)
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
