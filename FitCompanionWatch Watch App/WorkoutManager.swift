//
//  WorkoutManager.swift  (watchOS)
//  جلسة تمرين HealthKit: تخلي تطبيق الساعة شغال لما ينزل المعصم، وتعطينا النبض
//

import HealthKit
import Foundation
import Combine

final class WorkoutManager: NSObject, ObservableObject, HKWorkoutSessionDelegate, HKLiveWorkoutBuilderDelegate {

    @Published var running = false
    @Published var heartRate: Double = 0
    var onHeartRate: ((Double) -> Void)?

    private let store = HKHealthStore()
    private var session: HKWorkoutSession?
    private var builder: HKLiveWorkoutBuilder?

    override init() {
        super.init()
    }

    func requestAuthorization() {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        let read: Set<HKObjectType> = [HKQuantityType(.heartRate), HKQuantityType(.activeEnergyBurned)]
        let share: Set<HKSampleType> = [HKObjectType.workoutType()]
        store.requestAuthorization(toShare: share, read: read) { _, error in
            if let error { print("HealthKit auth error: \(error)") }
        }
    }

    func start() {
        let config = HKWorkoutConfiguration()
        config.activityType = .functionalStrengthTraining
        config.locationType = .indoor
        do {
            let s = try HKWorkoutSession(healthStore: store, configuration: config)
            let b = s.associatedWorkoutBuilder()
            b.dataSource = HKLiveWorkoutDataSource(healthStore: store, workoutConfiguration: config)
            s.delegate = self
            b.delegate = self
            session = s
            builder = b

            let startDate = Date()
            s.startActivity(with: startDate)
            b.beginCollection(withStart: startDate) { _, error in
                if let error { print("beginCollection error: \(error)") }
            }
            running = true
        } catch {
            print("Could not start workout session: \(error)")
        }
    }

    func stop() {
        session?.end()
        running = false
    }

    private func finish(at date: Date) {
        builder?.endCollection(withEnd: date) { [weak self] _, _ in
            Task { @MainActor in
                self?.builder?.finishWorkout { _, _ in }
            }
        }
    }

    // MARK: HKWorkoutSessionDelegate (تنادى من طابور خلفي)

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession,
                                    didChangeTo toState: HKWorkoutSessionState,
                                    from fromState: HKWorkoutSessionState, date: Date) {
        guard toState == .ended else { return }
        Task { @MainActor in self.finish(at: date) }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        print("Workout session error: \(error)")
        Task { @MainActor in self.running = false }
    }

    // MARK: HKLiveWorkoutBuilderDelegate

    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}

    nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        let hrType = HKQuantityType(.heartRate)
        guard collectedTypes.contains(hrType),
              let q = workoutBuilder.statistics(for: hrType)?.mostRecentQuantity() else { return }
        let bpm = q.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
        Task { @MainActor in
            self.heartRate = bpm
            self.onHeartRate?(bpm)
        }
    }
}
