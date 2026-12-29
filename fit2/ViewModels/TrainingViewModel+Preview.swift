import Foundation

// Sample data for previews only.
extension TrainingViewModel {
    static func preview(_ state: WorkoutState) -> TrainingViewModel {
        switch state {
        case .learning, .positioning, .cameraDenied: TrainingViewModel(state: state)
        case .counted: sample(state, repsDone: 9)
        case .wrong: wrongPreview
        case .lostFrame: lostPreview
        case .resting: restingPreview
        case .skipped: skippedPreview
        case .summary: finishedPreview
        default: sample(state, repsDone: 8)
        }
    }

    /// The rest before a new exercise.
    static var lastSetPreview: TrainingViewModel {
        let progress = WorkoutProgress(setNumber: 3, repsDone: 11, correctInSet: 11)
        let viewModel = TrainingViewModel(progress: progress, state: .counting)
        viewModel.countRep()
        viewModel.completeFeedback()        // the last rep shows as counted first, then the rest starts
        return viewModel
    }

    /// The second set of the first exercise.
    private static func sample(_ state: WorkoutState, repsDone: Int) -> TrainingViewModel {
        let progress = WorkoutProgress(setNumber: 2, repsDone: repsDone, correctInSet: repsDone)
        return TrainingViewModel(progress: progress, state: state)
    }

    private static var wrongPreview: TrainingViewModel {
        let viewModel = sample(.counting, repsDone: 8)
        viewModel.rejectRep(fix: "انزل أكثر")
        return viewModel
    }

    private static var lostPreview: TrainingViewModel {
        let viewModel = sample(.counting, repsDone: 8)
        viewModel.loseBody("ابتعد خطوة إلى الخلف.")
        return viewModel
    }

    private static var restingPreview: TrainingViewModel {
        let viewModel = sample(.counting, repsDone: 11)
        viewModel.countRep()
        viewModel.completeFeedback()
        return viewModel
    }

    private static var skippedPreview: TrainingViewModel {
        let viewModel = sample(.counting, repsDone: 8)
        viewModel.skipExercise()
        return viewModel
    }

    /// A whole workout, with one mistake in every set.
    private static var finishedPreview: TrainingViewModel {
        let viewModel = TrainingViewModel(state: .counting)
        while viewModel.state != .summary {
            switch viewModel.state {
            case .resting: viewModel.startNextSet()
            case .learning: viewModel.startPositioning()
            case .positioning: viewModel.positionReady()
            default:
                if viewModel.repsDone == 0 { viewModel.rejectRep(fix: "") }
                viewModel.countRep()
                viewModel.completeFeedback()
            }
        }
        return viewModel
    }
}
