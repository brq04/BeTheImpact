import Foundation

/// The break between two sets.
/// It follows the real time, so it stays right after a call or another app.
struct RestTimer {
    static let standard = 60        // seconds

    private(set) var total: Int
    private(set) var secondsLeft: Int
    private var endsAt: Date

    init(total: Int = standard, now: Date = .now) {
        self.total = total
        secondsLeft = total
        endsAt = now.addingTimeInterval(Double(total))
    }

    var elapsed: Int { total - secondsLeft }

    /// 1 → 0
    var progress: Double { Double(secondsLeft) / Double(total) }

    mutating func update(now: Date = .now) {
        secondsLeft = max(0, Int(endsAt.timeIntervalSince(now).rounded(.up)))
    }

    mutating func extend(by seconds: Int = 30) {
        total += seconds
        secondsLeft += seconds
        endsAt.addTimeInterval(Double(seconds))
    }

    /// The rest ended while the user was away from the app.
    func isOverdue(now: Date = .now) -> Bool { now.timeIntervalSince(endsAt) > 3 }
}
