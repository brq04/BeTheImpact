import Testing
@testable import fit2

/// The watch buttons, without the watch.
@MainActor
struct WatchCommandTests {
    private func workout(_ state: WorkoutState, reps: Int = 0) -> TrainingViewModel {
        TrainingViewModel(progress: WorkoutProgress(repsDone: reps, correctInSet: reps), state: state)
    }

    @Test func startOnTheExplanationOpensTheCamera() {
        let model = workout(.learning)
        WatchMirror().apply(.start, to: model)
        #expect(model.state == .positioning)
    }

    @Test func startWhilePositioningWaitsForTheCamera() {
        let model = workout(.positioning)
        WatchMirror().apply(.start, to: model)
        #expect(model.state == .positioning)
    }

    @Test func startWhilePausedResumes() {
        let model = workout(.paused)
        WatchMirror().apply(.start, to: model)
        #expect(model.state == .counting)
    }

    @Test func skipFromTheWatchSkipsTheExerciseAndShowsThePlan() {
        for state in [WorkoutState.learning, .positioning, .paused, .counting] {
            let model = workout(state)
            let id = model.exercise.id
            WatchMirror().apply(.skipExercise, to: model)
            #expect(model.state == .skipped)
            #expect(model.record.skippedIDs.contains(id))
        }
    }

    @Test func skipDoesNothingAfterTheWorkoutEnded() {
        let model = workout(.paused, reps: 4)
        WatchMirror().apply(.end, to: model)
        WatchMirror().apply(.skipExercise, to: model)
        #expect(model.state != .skipped)
    }

    @Test func endFromTheWatchEndsTheWorkoutWithoutAskingOnThePhone() {
        let model = workout(.paused, reps: 4)
        WatchMirror().apply(.end, to: model)
        #expect(model.isEndedEarly)
        #expect(!model.isEndConfirmPresented)
        #expect(WatchMirror.snapshot(of: model).phase == .done)
    }

    @Test func endWithNothingCountedLeavesTheScreen() {
        let model = workout(.paused)
        WatchMirror().apply(.end, to: model)
        #expect(model.exitRequest == .leave)
    }

    @Test func doneOnTheWatchClosesTheSummary() {
        let model = workout(.summary, reps: 3)
        WatchMirror().apply(.finish, to: model)
        #expect(model.exitRequest == .finish)
    }

    @Test func doneAfterEndingEarlyLeavesTheScreen() {
        let model = workout(.paused, reps: 4)
        WatchMirror().apply(.end, to: model)
        WatchMirror().apply(.finish, to: model)
        #expect(model.exitRequest == .leave)
    }

    @Test func afterASkipTheWatchShowsTheExerciseThatComesNext() {
        let model = workout(.counting)
        let skipped = model.exercise.name
        let next = model.nextExercise?.name
        WatchMirror().apply(.skipExercise, to: model)
        let snapshot = WatchMirror.snapshot(of: model)
        #expect(snapshot.exerciseName == next)
        #expect(snapshot.exerciseName != skipped)
    }
}
