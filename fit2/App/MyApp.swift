import SwiftUI

@main
struct MyApp: App {
    /// يظهر الـ onboarding أول مرة فقط
    @AppStorage("didFinishOnboarding") private var didFinishOnboarding = false

    init() {
        // One connection to the watch for the whole app (onboarding lesson and workout)
        PhoneWatchConnector.shared.activate()
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if didFinishOnboarding {
                    ContentView()
                        .task { await WorkoutReminder.setUp() }     // تعديل: تذكير التمرين كل يوم ٩ الصبح
                } else {
                    OnboardingFlowView { didFinishOnboarding = true }
                        .splash()
                }
            }
            .appEnvironment()
        }
    }
}
