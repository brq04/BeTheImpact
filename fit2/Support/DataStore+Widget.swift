import WidgetKit

extension DataStore {
    var todaySnapshot: TodaySnapshot {
        let finished = sessionFinishedToday
        return TodaySnapshot(duration: profile.plan.map { $0.minutes.counted(.minute) },
                             finishedAt: finished?.finishedAt,
                             result: finished.map { $0.summary.correctReps.counted(.correctRep) })
    }

    /// Called after every save, and when the app opens.
    func updateWidget() {
        guard !isPreview, todaySnapshot.save() else { return }
        WidgetCenter.shared.reloadTimelines(ofKind: TodaySnapshot.widgetKind)
    }
}
