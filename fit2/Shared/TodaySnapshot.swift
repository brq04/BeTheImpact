import Foundation

/// What the app tells the Home Screen widget. The words are ready to show, in the app's language.
///
/// There is an identical copy in `FitLiveActivity/TodayWidget`: the app writes it and the widget reads it, so change both together.
nonisolated struct TodaySnapshot: Codable, Equatable {
    static let groupID = "group.com.muniraalhajri.fit2"
    static let widgetKind = "TodayWidget"
    private static let key = "todaySnapshot"

    var duration: String?       // "15 دقيقة", or nil when the user has no plan yet
    var finishedAt: Date?       // the last time today's workout was finished
    var result: String?         // "87 عدّة صحيحة"

    /// Done until midnight, then it is a new day.
    func isDone(on date: Date) -> Bool {
        finishedAt.map { Calendar.current.isDate($0, inSameDayAs: date) } ?? false
    }

    /// `nil` until the App Group is turned on in Signing & Capabilities for the app and for the widget.
    private static var shared: UserDefaults? {
        guard FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupID) != nil else { return nil }
        return UserDefaults(suiteName: groupID)
    }

    static func load() -> TodaySnapshot {
        guard let data = shared?.data(forKey: key),
              let snapshot = try? JSONDecoder().decode(TodaySnapshot.self, from: data) else { return TodaySnapshot() }
        return snapshot
    }

    /// Returns `false` when nothing changed, so the widget is not drawn again for no reason.
    func save() -> Bool {
        guard let shared = Self.shared, self != Self.load(), let data = try? JSONEncoder().encode(self) else { return false }
        shared.set(data, forKey: Self.key)
        return true
    }
}
