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

    /// The engine and the screens share only the text id, so a typo in one of them breaks the link silently.
    @Test func engineAndScreensKnowTheSameExercises() {
        let engineIDs = Exercise.allCases.map { ExerciseLibrary.definition(for: $0).id }
        #expect(Set(engineIDs).count == engineIDs.count, "two engine exercises share an id")

        let screenIDs = Set(TrainingPlan.choices.flatMap(\.exercises).map(\.id))
        #expect(screenIDs == Set(engineIDs))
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

        while workout.isCounting {
            workout.countRep()
            workout.completeFeedback()
        }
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

@MainActor
struct SetupPhraseTests {
    @Test func placementAdviceDiffersByExercise() {
        let pushUp = AudioCoach.Phrase.intro(for: .pushUp)
        let squat = AudioCoach.Phrase.intro(for: .squat)
        let press = AudioCoach.Phrase.intro(for: .shoulderPress)
        #expect(Set([pushUp, squat, press]).count == 3)
        for text in [pushUp, squat, press] { #expect(text.contains("ضع الجوال")) }
    }

    @Test func repeatedStepBackSuggestsMovingInsteadOfAWall() {
        let first = AudioCoach.Phrase.text(for: .tooClose, attempt: 0)
        let third = AudioCoach.Phrase.text(for: .tooClose, attempt: 2)
        #expect(first != third)
        #expect(third.contains("غيّر مكان"))
        // The picture shown for it is known, so the screen does not fall back to a standing figure
        #expect(CoachText.symbol(for: third) != "figure.stand")
    }

    @Test func lastRepIsShownBeforeTheRest() {
        let workout = TrainingViewModel(progress: WorkoutProgress(repsDone: 11, correctInSet: 11), state: .counting)
        workout.countRep()
        #expect(workout.state == .counted)
        workout.completeFeedback()
        #expect(workout.state == .resting)
    }
}
