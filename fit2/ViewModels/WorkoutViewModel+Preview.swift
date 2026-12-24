import Foundation

// Sample data for previews only.
extension WorkoutViewModel {
    static func preview(_ state: WorkoutState) -> WorkoutViewModel {
        switch state {
        case .counted: sample(state, repsDone: 9)
        case .resting: restingPreview
        case .skipped: skippedPreview
        case .summary: finishedPreview
        default: sample(state, repsDone: 8)
        }
    }

    /// The second set of the first exercise.
    private static func sample(_ state: WorkoutState, repsDone: Int) -> WorkoutViewModel {
        let progress = WorkoutProgress(setNumber: 2, repsDone: repsDone, correctInSet: repsDone)
        return WorkoutViewModel(progress: progress, state: state)
    }

    private static var restingPreview: WorkoutViewModel {
        let viewModel = sample(.counting, repsDone: 11)
        viewModel.countRep()
        return viewModel
    }

    private static var skippedPreview: WorkoutViewModel {
        let viewModel = sample(.counting, repsDone: 8)
        viewModel.skipExercise()
        return viewModel
    }

    /// A whole workout, with one mistake in every set.
    private static var finishedPreview: WorkoutViewModel {
        let viewModel = WorkoutViewModel()
        while viewModel.state != .summary {
            if viewModel.state == .resting { viewModel.startNextSet() }
            if viewModel.repsDone == 0 { viewModel.rejectRep(mistake: "ركبتاك مائلتان للداخل", fix: "") }
            viewModel.countRep()
        }
        return viewModel
    }
}
