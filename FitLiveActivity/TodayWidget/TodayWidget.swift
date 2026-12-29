import SwiftUI
import WidgetKit

/// The Home Screen widget: "start" before today's workout, and "done" after it. A tap anywhere opens the app.
struct TodayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: TodaySnapshot.widgetKind, provider: TodayProvider()) { entry in
            TodayWidgetView(entry: entry)
        }
        .configurationDisplayName("تمرين اليوم")
        .description("ابدأ تمرينك من الشاشة الرئيسية.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

struct TodayEntry: TimelineEntry {
    let date: Date
    let snapshot: TodaySnapshot

    var isDone: Bool { snapshot.isDone(on: date) }
}

struct TodayProvider: TimelineProvider {
    private let sample = TodaySnapshot(duration: String(localized: "15 دقيقة"))

    func placeholder(in context: Context) -> TodayEntry { TodayEntry(date: .now, snapshot: sample) }

    func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
        completion(TodayEntry(date: .now, snapshot: context.isPreview ? sample : .load()))
    }

    /// The app asks for a new timeline when something changes. The only change without it is midnight.
    func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
        let now = Date.now
        let snapshot = TodaySnapshot.load()
        var entries = [TodayEntry(date: now, snapshot: snapshot)]
        if snapshot.isDone(on: now),
           let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: now)) {
            entries.append(TodayEntry(date: tomorrow, snapshot: snapshot))
        }
        completion(Timeline(entries: entries, policy: .never))
    }
}
