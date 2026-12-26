import SwiftUI

/// Colours of the machines screens (dark, with orange accents).
enum MachineTheme {
    static let ink = Color(red: 0.04, green: 0.04, blue: 0.04)
    static let screenBackground = Color(red: 0.085, green: 0.07, blue: 0.065)
    static let panelFill = Color(red: 0.10, green: 0.095, blue: 0.09)
    static let accent = Color(red: 1.0, green: 0.48, blue: 0.20)
    static let paleAccent = Color(red: 1.0, green: 0.68, blue: 0.48)
    static let softText = Color(white: 0.68)
}

extension View {
    /// Rounded dark card with a thin border.
    func machinePanel(radius: CGFloat = 20) -> some View {
        background(MachineTheme.panelFill, in: RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).stroke(Color.white.opacity(0.12)))
    }
}

struct MachineHeroBackground: View {
    var body: some View {
        UnevenRoundedRectangle(bottomLeadingRadius: 36, bottomTrailingRadius: 36)
            .fill(RadialGradient(colors: [Color(white: 0.25), Color(red: 0.12, green: 0.11, blue: 0.10)],
                                 center: .center, startRadius: 10, endRadius: 280))
            .ignoresSafeArea(edges: .top)
    }
}
