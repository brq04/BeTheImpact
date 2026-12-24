import SwiftUI

extension View {
    /// App-wide settings: right-to-left, dark only, orange tint. Used by the app and by previews.
    func appEnvironment() -> some View {
        environment(\.layoutDirection, .rightToLeft)
            .preferredColorScheme(.dark)
            .tint(Color.brand)
    }
}
