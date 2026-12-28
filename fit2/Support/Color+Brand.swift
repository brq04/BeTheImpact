import SwiftUI

extension Color {
    /// The app orange, read straight from Assets so it never falls back to system blue.
    static let brand = Color("AccentColor")

    /// The dark warm surface behind the Home card and the results.
    static let warmTop = Color(red: 0.19, green: 0.145, blue: 0.12)
    static let warmBottom = Color(red: 0.09, green: 0.07, blue: 0.06)
}
