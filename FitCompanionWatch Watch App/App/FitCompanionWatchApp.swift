//
//  FitCompanionWatchApp.swift  (watchOS)
//

import SwiftUI
import HealthKit
import WatchKit

extension Notification.Name {
    /// The phone started a workout and asked the watch app to open.
    static let phoneStartedWorkout = Notification.Name("phoneStartedWorkout")
}

/// The phone calls `HKHealthStore.startWatchApp`: this opens the watch app and tells it to start its workout session.
/// The session keeps the app alive and reachable even when the wrist is down.
final class WatchAppDelegate: NSObject, WKApplicationDelegate {
    /// True when the phone asked before the screen was ready to listen.
    static var isStartRequested = false

    func handle(_ workoutConfiguration: HKWorkoutConfiguration) {
        Self.isStartRequested = true
        NotificationCenter.default.post(name: .phoneStartedWorkout, object: nil)
    }
}

@main
struct FitCompanionWatchApp: App {
    @WKApplicationDelegateAdaptor(WatchAppDelegate.self) private var delegate

    var body: some Scene {
        WindowGroup {
            WatchContentView()
        }
    }
}
