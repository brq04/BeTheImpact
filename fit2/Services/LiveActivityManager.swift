//
//  LiveActivityManager.swift  (iOS — تطبيق الجوال)
//  يبدأ ويحدّث وينهي الـ Live Activity.
//  الساعة المقترنة تعرضه تلقائياً في الـ Smart Stack، والتحديثات اللي معها تنبيه (alert)
//  تطلع على الساعة كتنبيه مع اهتزاز — بدون ما نحتاج تطبيق ساعة متثبّت.
//

import ActivityKit
import Foundation

final class LiveActivityManager {

    static let shared = LiveActivityManager()

    typealias State = WorkoutActivityAttributes.ContentState

    private var activity: Activity<WorkoutActivityAttributes>?
    private var lastState: State?

    /// يبدأ Live Activity جديد للتمرين (وينهي أي واحد قديم)
    func start(exerciseName: String, state: State) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("Live Activities are disabled for this app")
            return
        }
        endAll()

        do {
            activity = try Activity.request(
                attributes: WorkoutActivityAttributes(exerciseName: exerciseName),
                content: content(state)
            )
            lastState = state
        } catch {
            print("Could not start Live Activity: \(error.localizedDescription)")
        }
    }

    /// يحدّث الشاشة، ولو فيه تنبيه يطلعه على الساعة مع اهتزاز
    func update(_ state: State, cue: HapticCue?) {
        guard let activity, cue != nil || !isSameAsLast(state) else { return }
        lastState = state

        let alert = cue.map {
            AlertConfiguration(title: "\($0.arabicName)", body: "\(state.reps) من \(state.target)", sound: .default)
        }
        let content = content(state)
        Task {
            await activity.update(content, alertConfiguration: alert)
        }
    }

    /// ينهي كل الـ Live Activities حقت التطبيق
    func endAll() {
        activity = nil
        lastState = nil
        let running = Activity<WorkoutActivityAttributes>.activities
        Task {
            for item in running {
                await item.end(nil, dismissalPolicy: .immediate)
            }
        }
    }

    /// بعد نهاية الراحة يصير المحتوى قديمًا، فتقول شاشة القفل «انتهت الراحة» بدون تحديث من التطبيق
    private func content(_ state: State) -> ActivityContent<State> {
        ActivityContent(state: state, staleDate: state.restEndsAt)
    }

    /// وقت نهاية الراحة يُحسب من جديد كل مرة، فيختلف بأجزاء من الثانية
    private func isSameAsLast(_ state: State) -> Bool {
        guard var last = lastState else { return false }
        if let old = last.restEndsAt, let new = state.restEndsAt, abs(old.timeIntervalSince(new)) < 2 { last.restEndsAt = new }
        return last == state
    }
}
