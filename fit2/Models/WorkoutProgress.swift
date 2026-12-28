import Foundation

/// One finished set.
struct SetResult: Equatable {
    let exerciseID: String
    let setNumber: Int
    let counted: Int
    let correct: Int        // correct from the first try
}

/// Where the user is in the workout, and what they did so far.
/// This is what gets saved, and what the workout starts again from.
struct WorkoutProgress: Equatable {
    var exerciseIndex = 0
    var setNumber = 1
    var repsDone = 0
    var correctInSet = 0
    var sets: [SetResult] = []
    var skippedIDs: [String] = []
    var corrections = 0
    var seconds = 0         // training time, without pauses
    var feeling: Feeling?
    var isFinished = false

    /// `false` for a workout the user only opened.
    var hasStarted: Bool {
        exerciseIndex > 0 || setNumber > 1 || repsDone > 0 || !sets.isEmpty || !skippedIDs.isEmpty || isFinished
    }

    /// "أنهيت مجموعة", "أنهيت مجموعتين". `nil` in the first set.
    var finishedSetsText: String? {
        switch setNumber {
        case ...1: nil
        case 2: String(localized: "أنهيت مجموعة")
        default: String(localized: "أنهيت مجموعتين")
        }
    }

    // MARK: - Changes

    mutating func countRep(isFirstTry: Bool) {
        repsDone += 1
        if isFirstTry { correctInSet += 1 }
    }

    /// Adds the current set to the results. A set without reps is not saved.
    mutating func saveSet(of exercise: TrainingExercise) {
        guard repsDone > 0 else { return }
        sets.append(SetResult(exerciseID: exercise.id, setNumber: setNumber, counted: repsDone, correct: correctInSet))
    }

    /// Moves to a set and starts it from zero.
    mutating func startSet(_ number: Int, exerciseIndex index: Int) {
        exerciseIndex = index
        setNumber = number
        repsDone = 0
        correctInSet = 0
    }

    mutating func moveToNextSet(of exercise: TrainingExercise) {
        if setNumber < exercise.sets {
            startSet(setNumber + 1, exerciseIndex: exerciseIndex)
        } else {
            startSet(1, exerciseIndex: exerciseIndex + 1)
        }
    }
}
