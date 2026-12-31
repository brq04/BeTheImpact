import Foundation
import Testing
@testable import fit2
#if canImport(UIKit)
import UIKit
#endif

/// The workout from the explanation to the summary, without the camera.
@MainActor
struct TrainingViewModelTests {
    /// A workout that is already counting.
    private func countingWorkout(reps: Int = 0, set: Int = 1) -> TrainingViewModel {
        let progress = WorkoutProgress(setNumber: set, repsDone: reps, correctInSet: reps)
        return TrainingViewModel(progress: progress, state: .counting)
    }

    private func finishSet(_ workout: TrainingViewModel) {
        while workout.isCounting {
            workout.countRep()
            workout.completeFeedback()      // the "counted" moment of the last rep ends at once in tests
        }
    }

    // MARK: - Accessibility settings

    @Test func theVoiceFollowsTheSettings() {
        #expect(!TrainingViewModel(settings: AccessibilitySettings()).isMuted)

        let workout = TrainingViewModel(settings: AccessibilitySettings(voiceGuidance: false))
        #expect(workout.isMuted)
        #expect(workout.isCoachMuted)
    }

    // MARK: - Position

    @Test func opensOnTheExplanation() {
        let workout = TrainingViewModel()
        #expect(workout.state == .learning)
        #expect(!workout.hasProgress)
    }

    @Test func countingStartsWhenThePositionIsRight() {
        let workout = TrainingViewModel()
        workout.startPositioning()
        workout.countRep()
        #expect(workout.repsDone == 0)

        workout.guidePosition("ابتعد خطوة إلى الخلف.")
        #expect(workout.instruction == "ابتعد خطوة إلى الخلف.")

        workout.positionReady()
        workout.countRep()
        #expect(workout.repsDone == 1)
    }

    @Test func losingTheBodyStopsTheCounting() {
        let workout = countingWorkout(reps: 3)
        workout.loseBody()
        workout.countRep()
        #expect(workout.state == .lostFrame)
        #expect(workout.repsDone == 3)

        workout.findBody()
        workout.countRep()
        #expect(workout.repsDone == 4)
    }

    @Test func deniedCameraShowsAWayOut() {
        let workout = TrainingViewModel()
        workout.cameraAccessChanged(isDenied: true)
        #expect(workout.state == .learning)         // no camera needed yet

        workout.startPositioning()
        workout.cameraAccessChanged(isDenied: true)
        #expect(workout.state == .cameraDenied)

        workout.cameraAccessChanged(isDenied: false)
        #expect(workout.state == .positioning)
    }

    /// The sentences are the ones in the team's `AudioCoach`.
    @Test(arguments: [("تحرك خطوة صغيرة إلى يمينك.", "arrow.right"), ("تحرك خطوة صغيرة إلى يسارك.", "arrow.left"),
                      ("اقترب خطوة إلى الأمام.", "arrow.up"), ("ابتعد خطوة إلى الخلف.", "arrow.down"),
                      ("استدر قليلًا، حتى يصبح جنبك نحو الجوال تمامًا.", "arrow.left.arrow.right"),
                      ("ارجع قليلًا، حتى يكون جنبك نحو الجوال تمامًا.", "arrow.left.arrow.right"),
                      ("واجه الجوال بجسمك بالكامل.", "figure.stand"), ("جملة جديدة", "figure.stand")])
    func theArrowMatchesTheSentence(sentence: String, symbol: String) {
        #expect(CoachText.symbol(for: sentence) == symbol)
    }

    // MARK: - Counting

    @Test func anIncompleteRepIsNotCounted() {
        let workout = countingWorkout(reps: 2)
        workout.rejectRep(fix: "انزل أكثر")
        #expect(workout.state == .wrong)
        #expect(workout.repsDone == 2)

        workout.countRep()          // the repeat is counted, but not as a first try
        #expect(workout.repsDone == 3)
        #expect(workout.progress.correctInSet == 2)
        #expect(workout.progress.corrections == 1)
    }

    @Test func aWrongRepWithoutACorrectionStillSaysSomething() {
        let workout = countingWorkout()
        workout.rejectRep(fix: "")
        #expect(workout.feedback.bannerText == "لم تُحتسب")
        #expect(workout.announcement == "لم تُحتسب. أعد العدّة.")
    }

    /// Everything else waits, so VoiceOver can finish reading a button.
    @Test func onlyAWrongRepInterruptsVoiceOver() {
        let workout = countingWorkout()
        workout.rejectRep(fix: "انزل أكثر")
        #expect(workout.isAnnouncementUrgent)

        workout.countRep()
        #expect(!workout.isAnnouncementUrgent)
        workout.loseBody()
        #expect(!workout.isAnnouncementUrgent)
    }

    @Test func nothingIsCountedWhilePausedOrLeaving() {
        let workout = countingWorkout(reps: 5)
        workout.close()
        workout.countRep()
        workout.dismissEndConfirm()
        workout.pause()
        workout.countRep()
        #expect(workout.repsDone == 5)

        workout.togglePause()
        #expect(workout.state == .counting)
    }

    @Test func everyRepIsANewEvent() {
        let workout = countingWorkout()
        workout.countRep()
        let events = workout.eventCount
        workout.countRep()
        #expect(workout.state == .counted)
        #expect(workout.eventCount == events + 1)
    }

    // MARK: - Rest

    @Test func finishingASetStartsTheRest() {
        let workout = countingWorkout()
        finishSet(workout)
        #expect(workout.state == .resting)

        workout.startNextSet()
        #expect(workout.state == .counting)
        #expect(workout.setNumber == 2)
        #expect(workout.repsDone == 0)
    }

    @Test func repeatingASetSavesItOnce() {
        let workout = countingWorkout()
        finishSet(workout)
        workout.restartSet()
        finishSet(workout)
        #expect(workout.progress.sets.count == 1)
    }

    @Test func endingDuringTheRestCountsTheSetOnce() {
        let workout = countingWorkout()
        finishSet(workout)
        let reps = workout.summary.totalReps
        workout.close()
        workout.endEarly()
        #expect(workout.summary.totalReps == reps)
        #expect(workout.progress.sets.count == 1)
        #expect(workout.progress.setNumber == 2)            // continues later from the next set
        #expect(workout.progress.repsDone == 0)
    }

    @Test func skippingDuringTheRestCountsTheSetOnce() {
        let workout = countingWorkout()
        finishSet(workout)
        let reps = workout.summary.totalReps
        workout.skipExercise()
        #expect(workout.state == .skipped)
        #expect(workout.summary.totalReps == reps)

        workout.returnToSkipped()
        #expect(workout.setNumber == 2)                     // not back in the set that is done
        #expect(workout.repsDone == 0)

        workout.skipExercise()
        workout.continueAfterSkip()
        #expect(workout.exercise == .pushUp)
        #expect(workout.summary.totalReps == reps)
    }

    @Test func skippingAfterTheLastSetOpensTheNextExercise() {
        let workout = countingWorkout(set: 3)
        finishSet(workout)
        workout.skipExercise()
        #expect(workout.exercise == .pushUp)
        #expect(workout.progress.skippedIDs.isEmpty)        // the finished exercise is not "skipped"
    }

    @Test func aNewExerciseWaitsOnItsExplanation() {
        let workout = countingWorkout(set: 3)
        finishSet(workout)
        workout.startNextSet()
        #expect(workout.state == .learning)
        #expect(workout.exercise == .pushUp)
    }

    @Test func aKnownExerciseGoesFromTheRestToTheCamera() {
        let progress = WorkoutProgress(setNumber: 3, repsDone: 11, correctInSet: 11)
        let workout = TrainingViewModel(progress: progress, knownExerciseIDs: ["push_up"], state: .counting)
        var guides = 0
        workout.onGuideStart = { guides += 1 }

        workout.countRep()
        workout.completeFeedback()
        #expect(workout.nextButtonTitle == "ابدأ تمرين الضغط")

        workout.startNextSet()
        #expect(workout.exercise == .pushUp)
        #expect(workout.state == .positioning)
        #expect(guides == 1)
    }

    @Test func restFollowsTheRealTime() {
        let start = Date.now
        var rest = RestTimer(total: 60, now: start)
        rest.update(now: start.addingTimeInterval(20))
        #expect(rest.secondsLeft == 40)

        rest.extend()
        #expect(rest.secondsLeft == 70)
        #expect(rest.elapsed == 20)

        rest.update(now: start.addingTimeInterval(500))
        #expect(rest.secondsLeft == 0)
        #expect(rest.isOverdue(now: start.addingTimeInterval(500)))
    }

    // MARK: - Skip and finish

    @Test func skippingAndComingBack() {
        let workout = countingWorkout(reps: 4)
        workout.skipExercise()
        #expect(workout.progress.skippedIDs.isEmpty)        // not decided yet

        workout.returnToSkipped()
        #expect(workout.state == .positioning)
        #expect(workout.repsDone == 4)

        workout.positionReady()
        workout.skipExercise()
        workout.continueAfterSkip()
        #expect(workout.exercise == .pushUp)
        #expect(workout.progress.skippedIDs == ["squat"])
    }

    @Test(arguments: TrainingPlan.allCases)
    func everyPlanCanBeFinished(plan: TrainingPlan) {
        let workout = TrainingViewModel(plan: plan, state: .counting)
        for _ in 0..<100 where workout.state != .summary {
            switch workout.state {
            case .learning: workout.startPositioning()
            case .positioning: workout.positionReady()
            case .resting: workout.startNextSet()
            default: finishSet(workout)
            }
        }
        #expect(workout.state == .summary)
        #expect(workout.summary.correctReps == workout.summary.totalReps)
        #expect(workout.progress.isFinished)
    }

    // MARK: - Ending early

    @Test func endingEarlyShowsWhatIsSaved() {
        let workout = countingWorkout(reps: 5)
        workout.close()
        workout.endEarly()
        #expect(workout.isEndedEarly)
        #expect(!workout.isEndConfirmPresented)
        #expect(!workout.isWatching)                        // the camera does not count any more
        #expect(workout.summary.correctReps == 5)           // the set in the middle counts too
        #expect(workout.progress.repsDone == 5)             // and it can be continued later
        #expect(!workout.progress.isFinished)

        workout.resume()                                    // from the watch, or VoiceOver's double tap
        workout.close()
        #expect(workout.state == .paused)
        #expect(!workout.isEndConfirmPresented)
    }

    @Test func thereIsNothingToShowBeforeTheFirstRep() {
        #expect(!countingWorkout().hasResults)
        #expect(countingWorkout(reps: 1).hasResults)
        let trial = TrainingViewModel(plan: .trial, progress: WorkoutProgress(repsDone: 2, correctInSet: 2), state: .counting)
        #expect(!trial.hasResults)                          // the onboarding has its own ending
    }

    // MARK: - Summary

    @Test func theSummarySaysWhatToWorkOn() {
        let sets = [SetResult(exerciseID: "squat", setNumber: 1, counted: 36, correct: 30),
                    SetResult(exerciseID: "push_up", setNumber: 1, counted: 8, correct: 4),
                    SetResult(exerciseID: "lunge", setNumber: 1, counted: 12, correct: 6)]
        let summary = WorkoutSummary(plan: .fullBody, progress: WorkoutProgress(sets: sets))
        #expect(summary.best?.id == "squat")
        #expect(summary.focus?.id == "lunge")               // never the best one, even with as many mistakes
        #expect(summary.scoreCaption == "عدّة صحيحة من 56")
        #expect(summary.spokenScore == "40 عدّة صحيحة من 56")
    }

    @Test func aPerfectWorkoutHasNothingToFix() {
        let sets = [SetResult(exerciseID: "lunge", setNumber: 1, counted: 12, correct: 12)]
        let summary = WorkoutSummary(plan: .fullBody, progress: WorkoutProgress(sets: sets, skippedIDs: ["squat"]))
        #expect(summary.isPerfect)
        #expect(summary.focus == nil)
        #expect(summary.best == nil)                        // one exercise has nothing to be better than
        #expect(summary.orderedResults.map(\.id) == ["lunge", "squat", "push_up"])
    }

    // MARK: - VoiceOver follows the phone

    /// The coach's voice reads the same texts when VoiceOver is off, so these four stay quiet.
    @Test(arguments: [WorkoutState.learning, .paused, .skipped, .summary])
    func theScreensNextToThePhoneAreQuietWithoutVoiceOver(state: WorkoutState) {
        let workout = TrainingViewModel.preview(state)
        #expect(workout.announcement == nil)

        workout.isVoiceOverOn = true
        #expect(workout.announcement != nil)
    }

    @Test func theCountIsSpokenEvenWithoutVoiceOver() {
        #expect(TrainingViewModel.preview(.counted).announcement == 9.arabicWord)
        #expect(TrainingViewModel.preview(.wrong).announcement == "لم تُحتسب. انزل أكثر")
        #expect(TrainingViewModel.preview(.resting).announcement != nil)
    }

    #if canImport(UIKit)
    @Test(arguments: TrainingPlan.allCases)
    func everyExerciseHasItsPictures(plan: TrainingPlan) {
        for picture in plan.exercises.map(\.picture) {
            #expect(UIImage(named: picture.start) != nil, "\(picture.start)")
            #expect(UIImage(named: picture.end) != nil, "\(picture.end)")
        }
    }
    #endif

    /// The camera can count only these. A new exercise needs both sides.
    @Test(arguments: TrainingPlan.allCases)
    func everyExerciseIsKnownToTheCamera(plan: TrainingPlan) {
        let known: Set = ["squat", "bicep_curl", "shoulder_press", "push_up", "lunge", "dumbbell_row", "deadlift"]
        #expect(known.isSuperset(of: plan.exercises.map(\.id)))
    }

    // MARK: - Choosing after a skip

    @Test func afterSkippingTheUserChoosesWhichExerciseToDoNext() {
        let workout = countingWorkout()
        workout.skipExercise()
        #expect(workout.state == .skipped)

        let lunge = workout.exercises[2]
        workout.chooseExercise(id: lunge.id)

        #expect(workout.progress.exerciseIndex == 2)
        #expect(workout.exercise.id == lunge.id)
        // The one between stays skipped, and nothing starts counting by itself
        #expect(workout.progress.skippedIDs.contains(workout.exercises[1].id))
        #expect(workout.state == .learning || workout.state == .positioning)
    }

    @Test func theUserCanGoBackToAnExerciseHeSkippedAfterMovingOn() {
        let workout = countingWorkout()
        let first = workout.exercises[0]
        workout.skipExercise()                                  // skips the first
        workout.chooseExercise(id: workout.exercises[2].id)     // goes to the third
        #expect(workout.progress.exerciseIndex == 2)
        workout.skipExercise()                                  // skips the third too

        workout.chooseExercise(id: first.id)                    // and goes back to the first

        #expect(workout.exercise.id == first.id)
        #expect(workout.progress.exerciseIndex == 0)
        #expect(!workout.progress.skippedIDs.contains(first.id))
    }

    @Test func chooseDoesNothingOutsideTheSkippedScreenOrOnTheSameExercise() {
        let workout = countingWorkout()
        workout.chooseExercise(id: workout.exercises[2].id)
        #expect(workout.progress.exerciseIndex == 0)

        workout.skipExercise()
        workout.chooseExercise(id: workout.exercise.id)
        #expect(workout.progress.exerciseIndex == 0)
        #expect(workout.state == .skipped)
    }
}
