import HealthKit
import WatchConnectivity

/// Opens the watch app when a workout starts, so the watch is running and reachable before the first rep.
/// Without this the watch app sleeps with the wrist down, and nothing reaches it.
@MainActor
enum WatchLauncher {
    private static let store = HKHealthStore()

    static func launch() {
        guard HKHealthStore.isHealthDataAvailable(),
              WCSession.isSupported(), WCSession.default.isWatchAppInstalled else { return }

        // The first time, the phone asks once to save the workout in Health.
        store.requestAuthorization(toShare: [HKObjectType.workoutType()], read: []) { _, error in
            if let error { print("[WC] HealthKit auth error: \(error.localizedDescription)") }
            let config = HKWorkoutConfiguration()
            config.activityType = .functionalStrengthTraining
            config.locationType = .indoor
            store.startWatchApp(with: config) { success, error in
                print("[WC] startWatchApp success=\(success) error=\(String(describing: error))")
            }
        }
    }
}
