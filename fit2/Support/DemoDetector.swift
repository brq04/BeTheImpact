import Foundation

/// Pretends to be the camera, so the workout moves on its own until the team's code is connected.
/// Delete this file then. The words come from their `AudioCoach` and `WatchBridge`.
enum DemoDetector {
    @MainActor
    static func run(_ viewModel: TrainingViewModel) async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(3))
            if Task.isCancelled { return }

            switch viewModel.state {
            case .positioning:
                guide(viewModel)
            case .counting where viewModel.repsDone == 4 && viewModel.setNumber == 1 && !viewModel.isRepeating:
                viewModel.rejectRep(fix: fix(for: viewModel.exercise))
            case .counting:
                viewModel.countRep()
            default:
                break       // the other screens wait for the user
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
