import Foundation

/// Pretends to be the camera, so the workout moves on its own until the team's code is connected.
/// Delete this file then. The words come from their `AudioCoach` and `WatchBridge`.
enum DemoDetector {
    @MainActor
    static func run(_ viewModel: TrainingViewModel) async {
        var leftIn: Set<String> = []        // exercises where the body already left the picture
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(3))
            if Task.isCancelled { return }
            step(viewModel, leftIn: &leftIn)
        }
    }

    /// One thing the camera could say.
    @MainActor
    static func step(_ viewModel: TrainingViewModel, leftIn: inout Set<String>) {
        switch viewModel.state {
        case .positioning: guide(viewModel)
        case .lostFrame: viewModel.findBody()
        case .counting where viewModel.repsDone == 4 && !viewModel.isRepeating: surprise(viewModel, leftIn: &leftIn)
        case .counting, .wrong, .unsure: viewModel.countRep()
        default: break       // the other screens wait for the user
        }
    }

    /// Every exercise shows each case once: a wrong rep in the first set,
    /// an unclear one in the second, and leaving the picture in the third.
    @MainActor
    private static func surprise(_ viewModel: TrainingViewModel, leftIn: inout Set<String>) {
        switch viewModel.setNumber {
        case 1:
            viewModel.rejectRep(fix: fix(for: viewModel.exercise))
        case 2:
            viewModel.flagUnsureRep()
        default:
            if leftIn.insert(viewModel.exercise.id).inserted {
                viewModel.loseBody("ابتعد خطوة إلى الخلف.")
            } else {
                viewModel.countRep()
            }
        }
    }

    /// Too close, then facing the wrong way, then ready.
    @MainActor
    private static func guide(_ viewModel: TrainingViewModel) {
        let turn = viewModel.exercise == .shoulderPress
            ? "واجه الجوال بجسمك بالكامل."
            : "استدر ربع دورة باتجاه عقارب الساعة، حتى يصبح جنبك نحو الجوال."
        switch viewModel.instruction {
        case CoachText.intro: viewModel.guidePosition("ابتعد خطوة إلى الخلف.")
        case turn: viewModel.positionReady()
        default: viewModel.guidePosition(turn)
        }
    }

    private static func fix(for exercise: TrainingExercise) -> String {
        switch exercise {
        case .curl: "ارفع الدمبل أكثر"
        case .shoulderPress: "مدّ ذراعك لفوق"
        case .row: "اسحب أكثر"
        default: "انزل أكثر"
        }
    }
}
