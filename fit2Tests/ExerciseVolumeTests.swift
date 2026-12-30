import Foundation
import Testing
@testable import fit2

/// The sets and reps the user chooses. They are saved on the phone, so each test cleans up after itself.
@MainActor
@Suite(.serialized)
struct ExerciseVolumeTests {

    @Test func aChosenNumberReplacesTheDefault() {
        defer { ExerciseVolume.reset(exerciseID: "squat") }
        ExerciseVolume.save(exerciseID: "squat", sets: 2, reps: 8)
        let squat = ExerciseVolume.apply(to: .squat)
        #expect(squat.sets == 2)
        #expect(squat.target == 8)
    }

    @Test func numbersOutsideTheLimitsAreBroughtBack() {
        defer { ExerciseVolume.reset(exerciseID: "squat") }
        ExerciseVolume.save(exerciseID: "squat", sets: 99, reps: 0)
        let squat = ExerciseVolume.apply(to: .squat)
        #expect(squat.sets == ExerciseVolume.sets.upperBound)
        #expect(squat.target == ExerciseVolume.reps.lowerBound)
    }

    @Test func resetGivesTheOriginalNumbersBack() {
        ExerciseVolume.save(exerciseID: "squat", sets: 5, reps: 20)
        ExerciseVolume.reset(exerciseID: "squat")
        let squat = ExerciseVolume.apply(to: .squat)
        #expect(squat.sets == TrainingExercise.squat.sets)
        #expect(squat.target == TrainingExercise.squat.target)
    }

    @Test func aPlanGetsTheNumbersOfItsExercisesAndNothingElseChanges() {
        defer { ExerciseVolume.reset(exerciseID: "lunge") }
        ExerciseVolume.save(exerciseID: "lunge", sets: 4, reps: 10)
        let plan = ExerciseVolume.apply(to: .fullBody)
        #expect(plan.id == TrainingPlan.fullBody.id)
        #expect(plan.exercises.first { $0.id == "lunge" }?.sets == 4)
        #expect(plan.exercises.first { $0.id == "squat" }?.sets == TrainingExercise.squat.sets)
    }

    @Test func theFirstTryInTheOnboardingNeverChanges() {
        defer { ExerciseVolume.reset(exerciseID: "squat") }
        ExerciseVolume.save(exerciseID: "squat", sets: 5, reps: 20)
        let trial = ExerciseVolume.apply(to: .trial)
        #expect(trial.exercises[0].sets == 1)
        #expect(trial.exercises[0].target == 3)
    }

    @Test func theCoachSaysTheCameraIsOnBeforeWhereToPutThePhone() {
        for exercise in [Exercise?.none] + Exercise.allCases.map(Optional.some) {
            let text = AudioCoach.Phrase.intro(for: exercise)
            #expect(text.hasPrefix(AudioCoach.Phrase.cameraOn))
        }
    }
}
