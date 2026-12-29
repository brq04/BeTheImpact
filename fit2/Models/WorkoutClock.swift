import Foundation

/// Training time. It runs only while reps are being counted.
struct WorkoutClock {
    private var saved: Int
    private var startedAt: Date?

    init(seconds: Int = 0) { saved = seconds }

    var seconds: Int {
        saved + Int(startedAt.map { Date.now.timeIntervalSince($0) } ?? 0)
    }

    mutating func start() {
        if startedAt == nil { startedAt = .now }
    }

    mutating func stop() {
        saved = seconds
        startedAt = nil
    }

    mutating func add(_ seconds: Int) { saved += seconds }
}
