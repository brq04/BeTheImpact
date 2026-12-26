import Foundation
import Testing
@testable import fit2

/// The parts of the engine and watch connection that need no camera and no watch.
@MainActor
struct EngineIntegrationTests {

    @Test func everyFrontendExerciseHasAnEngineExercise() {
        for exercise in TrainingPlan.fullBody.exercises {
            #expect(ExerciseCorrection.exercise(withID: exercise.id) != nil, "no engine exercise for \(exercise.id)")
        }
    }

    @Test func noExerciseGivesAdviceUntilItsRulesAreValidated() {
        for exercise in Exercise.allCases {
            #expect(ExerciseLibrary.definition(for: exercise).validated == false)
        }
    }

    @Test func watchSeesTheSetAndTheRest() {
        let workout = TrainingViewModel(state: .counting)
        #expect(WatchMirror.snapshot(of: workout).phase == .counting)
        #expect(WatchMirror.snapshot(of: workout).totalSets == workout.setsTotal)

        while workout.isCounting { workout.countRep() }
        let rest = WatchMirror.snapshot(of: workout)
        #expect(rest.phase == .rest)
        #expect(rest.restEndsAt != nil)
        #expect(WatchMirror.cue(for: workout) == .setDone)
    }

    @Test func unsureRepVibratesAsNotCounted() {
        let workout = TrainingViewModel(state: .counting)
        workout.flagUnsureRep()
        #expect(WatchMirror.cue(for: workout) == .notCounted)
        #expect(WatchMirror.snapshot(of: workout).correctionText == nil)
    }

    @Test func notCountedRepWithoutAdviceVibratesAsNotCounted() {
        let workout = TrainingViewModel(state: .counting)
        workout.rejectRep(fix: "")
        #expect(WatchMirror.cue(for: workout) == .notCounted)
        #expect(workout.repsDone == 0)
    }

    @Test func repGivesOneGoodVibration() {
        let workout = TrainingViewModel(state: .counting)
        workout.countRep()
        #expect(WatchMirror.cue(for: workout) == .good)
        #expect(WatchMirror.snapshot(of: workout).reps == 1)
    }
}
