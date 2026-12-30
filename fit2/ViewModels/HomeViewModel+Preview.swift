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
        return HomeViewModel(store: store, healthReader: SampleHealth())
    }
}

/// Health without a watch, for previews and tests.
struct SampleHealth: HealthReading {
    var numbers = WorkoutHealth(calories: 84, heartRate: 124)
    var isAsked = true

    func canAsk() async -> Bool { !isAsked }
    func ask() async {}
    func follow(_ period: DateInterval, onChange: (WorkoutHealth?) -> Void) async { onChange(numbers) }
}
