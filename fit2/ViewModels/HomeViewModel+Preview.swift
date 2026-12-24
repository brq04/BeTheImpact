import Foundation

// Sample data for previews only.
extension HomeViewModel {
    static func preview(_ state: HomeState) -> HomeViewModel {
        let store: DataStore = switch state {
        case .noPlan: .emptyPreview
        case .ready: .preview()
        case .inProgress: .preview(workout: TrainingViewModel.preview(.paused).progress)
        case .done: .preview(workout: TrainingViewModel.preview(.summary).progress)
        }
        return HomeViewModel(store: store)
    }
}
