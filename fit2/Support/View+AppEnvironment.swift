import SwiftUI

extension View {
    /// App-wide settings: Arabic with 1 2 3 digits, right-to-left, dark only, orange tint.
    /// Used by the app and by previews.
    func appEnvironment() -> some View {
        environment(\.layoutDirection, .rightToLeft)
            .environment(\.locale, .app)
            .preferredColorScheme(.dark)
            .tint(Color.brand)
    }
}

extension Locale {
    static let app = Locale(identifier: "ar@numbers=latn")
}
