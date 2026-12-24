import Foundation

// Sample data for previews only.
extension HomeViewModel {
    static func preview(_ state: HomeState) -> HomeViewModel {
        HomeViewModel(state: state, activity: .preview(for: state))
    }
}

extension TodayActivity {
    static func preview(for state: HomeState) -> TodayActivity {
        switch state {
        case .inProgress:
            TodayActivity(minutes: 6, minutesGoal: 25, calories: 100, caloriesGoal: 300, accuracy: 83)
        case .done:
            TodayActivity(minutes: 15, minutesGoal: 25, calories: 180, caloriesGoal: 300, accuracy: 85)
        case .noSchedule, .ready:
            TodayActivity(minutes: 0, minutesGoal: 25, calories: 60, caloriesGoal: 300, accuracy: nil)
        }
    }
}
