import Foundation
import Observation

enum HomeState: CaseIterable {
    case noSchedule
    case ready
    case inProgress
    case done
}

/// Everything the top card needs to draw itself.
struct HomeCardContent {
    let eyebrow: String
    let isSuccess: Bool
    let title: String
    let detail: String
    let buttonTitle: String
    let buttonSymbol: String
    let isPrimaryButton: Bool
    let exercisesDone: Int
    let exercisesTotal: Int      // 0 hides the progress bar
}

@Observable
final class HomeViewModel {
    var state: HomeState
    var activity: TodayActivity

    private let exercisesTotal = 3   // temporary: comes from the schedule later

    init(state: HomeState, activity: TodayActivity) {
        self.state = state
        self.activity = activity
    }

    // MARK: - Card

    // Workout texts are temporary. They will come from the schedule data.
    var card: HomeCardContent {
        switch state {
        case .noSchedule:
            HomeCardContent(eyebrow: "لا جدول لديك بعد", isSuccess: false, title: "أنشئ جدولك",
                            detail: "اختر تمارينك، وسأذكّرك بوقت التمرين.",
                            buttonTitle: "أنشئ جدولك", buttonSymbol: "plus",
                            isPrimaryButton: true, exercisesDone: 0, exercisesTotal: 0)
        case .ready:
            HomeCardContent(eyebrow: "تمرين اليوم", isSuccess: false, title: "الجسم كامل",
                            detail: "١٥ دقيقة · ٣ تمارين",
                            buttonTitle: "ابدأ التمرين", buttonSymbol: "bolt.fill",
                            isPrimaryButton: true, exercisesDone: 0, exercisesTotal: exercisesTotal)
        case .inProgress:
            HomeCardContent(eyebrow: "توقّفت في المنتصف", isSuccess: false, title: "الجسم كامل",
                            detail: "سكوات · المجموعة ٢ من ٣",
                            buttonTitle: "استأنف التمرين", buttonSymbol: "play.fill",
                            isPrimaryButton: true, exercisesDone: 1, exercisesTotal: exercisesTotal)
        case .done:
            HomeCardContent(eyebrow: "أنهيت تمرين اليوم", isSuccess: true, title: "أحسنت",
                            detail: "استرح اليوم، أو أضف تمرينًا آخر.",
                            buttonTitle: "أضف تمرينًا آخر", buttonSymbol: "plus",
                            isPrimaryButton: false, exercisesDone: exercisesTotal, exercisesTotal: exercisesTotal)
        }
    }

    /// "٣ تمارين" before starting, "١ من ٣ تمارين" after.
    var progressText: String {
        let content = card
        return content.exercisesDone == 0
            ? "\(content.exercisesTotal.arabic) تمارين"
            : "\(content.exercisesDone.arabic) من \(content.exercisesTotal.arabic) تمارين"
    }

    // MARK: - Activity

    var accuracyText: String { activity.accuracy.map { "٪\($0.arabic)" } ?? "—" }

    /// One sentence for VoiceOver.
    var activitySummary: String {
        var parts = ["نشاطك اليوم",
                     "\(activity.minutes.arabic) دقيقة تمرين من \(activity.minutesGoal.arabic)",
                     "\(activity.calories.arabic) سعرة من \(activity.caloriesGoal.arabic)"]
        if let accuracy = activity.accuracy {
            parts.append("العدّات الصحيحة \(accuracy.arabic) بالمئة")
        }
        return parts.joined(separator: "، ")
    }

    // MARK: - Actions

    func cardButtonTapped() {
        // TODO: navigate based on `state` (schedule, workout, resume).
    }
}
