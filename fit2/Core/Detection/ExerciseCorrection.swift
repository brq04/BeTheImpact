import Foundation

/// What is said and felt when a rep did not reach the target.
/// Only used for exercises whose rules were validated (`ExerciseDefinition.validated`).
/// For the others the app only says the rep was not counted, with no advice.
enum ExerciseCorrection {

    static func text(for exercise: Exercise) -> String {
        switch exercise {
        case .squat, .lunge, .pushUp, .deadlift: String(localized: "انزل أكثر")
        case .curl: String(localized: "ارفع الدمبل أكثر")
        case .shoulderPress: String(localized: "مدّ ذراعك لفوق")
        case .row: String(localized: "اسحب أكثر")
        }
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
