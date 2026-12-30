import HealthKit
import WatchConnectivity

/// What Home needs from Health. Previews and tests use a sample instead.
protocol HealthReading {
    /// There is a watch with the app on it, and the user has not been asked yet.
    func canAsk() async -> Bool

    /// Shows Health's own permission screen.
    func ask() async

    /// Reads the numbers of the workout done in this period, and again when the watch adds more. Runs until it is cancelled.
    func follow(_ period: DateInterval, onChange: (WorkoutHealth?) -> Void) async
}

/// Only reads. The watch app is the one that saves the workout.
struct HealthReader: HealthReading {
    private static let store = HKHealthStore()
    private static let calories = HKQuantityType(.activeEnergyBurned)
    private static let heartRate = HKQuantityType(.heartRate)
    private static let readTypes: Set<HKObjectType> = [HKObjectType.workoutType(), calories, heartRate]

    func canAsk() async -> Bool {
        guard HKHealthStore.isHealthDataAvailable(), await hasWatchApp() else { return false }
        let status = try? await Self.store.statusForAuthorizationRequest(toShare: [], read: Self.readTypes)
        return status == .shouldRequest
    }

    func ask() async {
        do {
            try await Self.store.requestAuthorization(toShare: [], read: Self.readTypes)
        } catch {
            print("[Health] could not ask: \(error.localizedDescription)")
        }
    }

    func follow(_ period: DateInterval, onChange: (WorkoutHealth?) -> Void) async {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            // Also a workout that began a little before the first rep
            HKQuery.predicateForSamples(withStart: period.start, end: period.end),
            // The kind the watch app saves
            HKQuery.predicateForWorkouts(with: .functionalStrengthTraining)
        ])
        let query = HKAnchoredObjectQueryDescriptor(predicates: [.workout(predicate)], anchor: nil)
        var workouts: [HKWorkout] = []
        do {
            for try await update in query.results(for: Self.store) {
                workouts += update.addedSamples
                onChange(Self.total(of: workouts))
            }
        } catch {
            // No permission yet. The card stays without these numbers.
            print("[Health] could not read: \(error.localizedDescription)")
        }
    }

    /// More than one when the user left the workout and came back.
    private static func total(of workouts: [HKWorkout]) -> WorkoutHealth? {
        let burned = workouts.reduce(0) { total, workout in
            total + (workout.statistics(for: calories)?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0)
        }
        let beatsPerMinute = HKUnit.count().unitDivided(by: .minute())
        let rates = workouts.compactMap { workout in
            workout.statistics(for: heartRate)?.averageQuantity()
                .map { (rate: $0.doubleValue(for: beatsPerMinute), duration: workout.duration) }
        }
        let duration = rates.reduce(0) { $0 + $1.duration }
        let average = duration > 0 ? rates.reduce(0) { $0 + $1.rate * $1.duration } / duration : nil
        return WorkoutHealth(calories: burned, heartRate: average)
    }

    /// The connection with the watch takes a moment after the app opens.
    private func hasWatchApp() async -> Bool {
        guard WCSession.isSupported() else { return false }
        for _ in 0..<10 where WCSession.default.activationState != .activated {
            try? await Task.sleep(for: .milliseconds(300))
        }
        return WCSession.default.isWatchAppInstalled
    }
}
