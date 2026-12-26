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
                      ("استدر قليلًا باتجاه عقارب الساعة.", "arrow.clockwise"),
                      ("استدر قليلًا عكس عقارب الساعة.", "arrow.counterclockwise"),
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
        #expect(workout.summary.accuracy == 100)
        #expect(workout.progress.isFinished)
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
}
