import SwiftUI

@main
struct MyApp: App {
    /// يظهر الـ onboarding أول مرة فقط
    @AppStorage("didFinishOnboarding") private var didFinishOnboarding = false

    var body: some Scene {
        WindowGroup {
            Group {
                if didFinishOnboarding {
                    ContentView()
                } else {
                    OnboardingFlowView { didFinishOnboarding = true }
                }
            }
            .appEnvironment()
        }
    }
}
