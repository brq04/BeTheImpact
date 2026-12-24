import SwiftUI

@main
struct fit2Companion_Watch_AppApp: App {
    init() {
        // يبدأ الاتصال بالجوال أول ما يفتح التطبيق
        _ = WatchHapticReceiver.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
