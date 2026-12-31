import Testing
@testable import fit2

/// What the watch shows and when it vibrates, without the watch.
@MainActor
struct WatchSnapshotTests {
    /// Counts one set to its last rep.
    private func finishSet(of workout: TrainingViewModel) {
        while workout.isCounting {
            workout.countRep()
            workout.completeFeedback()
        }
    }

    @Test func theResultIsTheSameAsOnThePhone() {
        let workout = TrainingViewModel(state: .counting)
        workout.rejectRep(fix: "")
        finishSet(of: workout)
        workout.startNextSet()
        workout.countRep()
        WatchMirror().apply(.pause, to: workout)
        WatchMirror().apply(.end, to: workout)

        let snapshot = WatchMirror.snapshot(of: workout)
        #expect(snapshot.phase == .done)
        #expect(snapshot.goodReps == workout.summary.correctReps)
        #expect(snapshot.totalReps == workout.summary.totalReps)
        #expect(snapshot.totalReps == workout.repsTarget + 1)
        #expect(snapshot.goodReps == snapshot.totalReps - 1)        // one rep was right only after a correction
    }

    @Test func theRestNamesTheNextExerciseOnlyAfterTheLastSet() {
        let workout = TrainingViewModel(state: .counting)
        finishSet(of: workout)
        #expect(WatchMirror.snapshot(of: workout).nextExerciseName == nil)

        while workout.isNextSetSameExercise {
            workout.startNextSet()
            finishSet(of: workout)
        }
        let rest = WatchMirror.snapshot(of: workout)
        #expect(rest.phase == .rest)
        #expect(rest.nextExerciseName != nil)
        #expect(rest.nextExerciseName == workout.nextExercise?.name)
    }

    @Test func leavingThePictureVibratesOnce() {
        let workout = TrainingViewModel(state: .counting)
        workout.loseBody("1")
        #expect(WatchMirror.cue(for: workout) == .lost)
        workout.loseBody("2")
        #expect(WatchMirror.cue(for: workout) == nil)
        workout.findBody()
        #expect(WatchMirror.cue(for: workout) == .found)
    }
}
