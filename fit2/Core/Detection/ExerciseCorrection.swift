import Foundation

/// What is said and felt when a rep did not reach the target.
/// Used for exercises with `ExerciseDefinition.validated == true`.
/// Exercises with it false only say the rep was not counted, with no advice.
enum ExerciseCorrection {

    static func text(for exercise: Exercise) -> String {
        switch exercise {
        case .squat, .lunge, .pushUp, .deadlift: String(localized: "انزل أكثر")
        case .curl: String(localized: "ارفع الدمبل أكثر")
        case .shoulderPress: String(localized: "مدّ ذراعك لفوق")
        case .row: String(localized: "اسحب أكثر")
        }
    }

    /// What is said when the rep reached the target but the body position was wrong. nil: no position rule for this exercise.
    static func formText(for exercise: Exercise) -> String? {
        switch exercise {
        case .squat: String(localized: "ارفع صدرك أكثر")
        case .lunge: String(localized: "ارفع صدرك، وخلّ ظهرك مستقيم")
        case .curl: String(localized: "لا تميل بظهرك")
        case .pushUp: String(localized: "شدّ بطنك، وخلّ جسمك خط مستقيم")
        case .shoulderPress, .row, .deadlift: nil
        }
    }

    /// The vibration for what was said: a position fault vibrates as "wrong form", the rest by the movement.
    static func cue(for exercise: Exercise, fix: String) -> HapticCue {
        fix == formText(for: exercise) ? .wrongForm : cue(for: exercise)
    }

    /// The watch vibration that goes with the correction.
    static func cue(for exercise: Exercise) -> HapticCue {
        switch exercise {
        case .squat, .lunge, .pushUp, .deadlift: .goLower
        case .curl, .shoulderPress: .fixUp
        case .row: .wrongForm
        }
    }

    /// The engine exercise that has this id (`TrainingExercise.id` == `ExerciseDefinition.id`).
    static func exercise(withID id: String) -> Exercise? {
        Exercise.allCases.first { ExerciseLibrary.definition(for: $0).id == id }
    }
}
