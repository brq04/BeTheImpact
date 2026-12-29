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

    private var activity: Activity<WorkoutActivityAttributes>?
    private var lastAlert = Date.distantPast

    /// أقل وقت بين تنبيهين، عشان ما تتكدس الاهتزازات على الساعة
    private let minAlertGap: TimeInterval = 1.0

    /// يبدأ Live Activity جديد للتمرين (وينهي أي واحد قديم)
    func start(exerciseName: String, target: Int) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("Live Activities are disabled for this app")
            return
        }
        endAll()

        let state = WorkoutActivityAttributes.ContentState(
            reps: 0, target: target, cueText: String(localized: "بانتظار التمرين"), isError: false, setDone: false
        )
        do {
            activity = try Activity.request(
                attributes: WorkoutActivityAttributes(exerciseName: exerciseName),
                content: ActivityContent(state: state, staleDate: nil)
            )
        } catch {
            print("Could not start Live Activity: \(error.localizedDescription)")
        }
    }

    /// يحدّث العداد، ولو فيه تنبيه يطلعه على الساعة مع اهتزاز
    func update(reps: Int, target: Int, cue: HapticCue?) {
        guard let activity else { return }

        let state = WorkoutActivityAttributes.ContentState(
            reps: reps,
            target: target,
            cueText: cue?.arabicName ?? String(localized: "تكرار \(reps)"),
            isError: cue?.isError ?? false,
            setDone: cue == .setDone
        )

        var alert: AlertConfiguration? = nil
        if let cue, shouldAlert(for: cue) {
            lastAlert = Date()
            alert = AlertConfiguration(
                title: "\(cue.arabicName)",
                body: "\(reps) من \(target)",
                sound: .default
            )
        }

        let content = ActivityContent(state: state, staleDate: nil)
        Task {
            await activity.update(content, alertConfiguration: alert)
        }
    }

    /// ينهي كل الـ Live Activities حقت التطبيق
    func endAll() {
        activity = nil
        let running = Activity<WorkoutActivityAttributes>.activities
        Task {
            for item in running {
                await item.end(nil, dismissalPolicy: .immediate)
            }
        }
    }

    /// التنبيهات المهمة (نهاية الجولة) دايماً تطلع، والباقي فيه حد أدنى للوقت بينهم
    private func shouldAlert(for cue: HapticCue) -> Bool {
        if cue == .setDone { return true }
        return Date().timeIntervalSince(lastAlert) >= minAlertGap
    }
}
