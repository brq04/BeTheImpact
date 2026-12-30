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

    @Test func everyExerciseSaysWhatToFixWhenARepIsNotDeepEnough() {
        for exercise in Exercise.allCases {
            #expect(ExerciseLibrary.definition(for: exercise).validated)
            #expect(!ExerciseCorrection.text(for: exercise).isEmpty)
        }
    }

    // A side view of a squat, drawn from angles: knee angle and how far the torso leans from vertical.
    private func squatFrame(kneeAngle: Double, lean: Double) -> [PoseJoint: Joint] {
        let radians = { (degrees: Double) in degrees * .pi / 180 }
        let ankle = CGPoint(x: 0.5, y: 0.1)
        let knee = CGPoint(x: 0.5, y: 0.4)
        let hip = CGPoint(x: knee.x + 0.3 * sin(radians(kneeAngle)), y: knee.y - 0.3 * cos(radians(kneeAngle)))
        let shoulder = CGPoint(x: hip.x + 0.3 * sin(radians(lean)), y: hip.y + 0.3 * cos(radians(lean)))
        func joint(_ point: CGPoint) -> Joint { Joint(point: point, confidence: 1) }
        return [.leftShoulder: joint(shoulder), .leftHip: joint(hip), .leftKnee: joint(knee), .leftAnkle: joint(ankle)]
    }

    private func squatRep(lean: Double, bottom: Double) -> EngineState {
        let engine = ExerciseEngine(ExerciseLibrary.squat)
        var state = EngineState()
        for angle in [170.0, bottom, 170.0] {
            for _ in 0..<40 { state = engine.update(joints: squatFrame(kneeAngle: angle, lean: lean), aspect: 1) }
        }
        return state
    }

    @Test func deepUprightSquatCounts() {
        let state = squatRep(lean: 20, bottom: 90)
        #expect(state.reps == 1)
        #expect(state.formFaults == 0)
        #expect(state.incompleteReps == 0)
    }

    @Test func deepSquatLeaningTooFarForwardIsAFormFaultNotARep() {
        let state = squatRep(lean: 80, bottom: 90)
        #expect(state.reps == 0)
        #expect(state.formFaults == 1)
    }

    @Test func shallowSquatIsIncompleteNotAFormFault() {
        let state = squatRep(lean: 20, bottom: 120)
        #expect(state.reps == 0)
        #expect(state.incompleteReps == 1)
        #expect(state.formFaults == 0)
    }

    @Test func aFormFaultVibratesAsWrongFormAndADepthFaultAsGoLower() {
        let form = ExerciseCorrection.formText(for: .squat) ?? ""
        #expect(!form.isEmpty)
        #expect(ExerciseCorrection.cue(for: .squat, fix: form) == .wrongForm)
        #expect(ExerciseCorrection.cue(for: .squat, fix: ExerciseCorrection.text(for: .squat)) == .goLower)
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
