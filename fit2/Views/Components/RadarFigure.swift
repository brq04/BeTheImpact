import SwiftUI

/// Rings around a standing figure. Decoration only.
struct RadarFigure: View {
    var body: some View {
        ZStack {
            Circle().strokeBorder(Color.brand.opacity(0.25), lineWidth: 1.5)
            Circle().strokeBorder(Color.brand.opacity(0.45), lineWidth: 1.5).padding(18)
            Circle().fill(Color.brand.opacity(0.2)).padding(36)
            Circle().strokeBorder(Color.brand, lineWidth: 1.5).padding(36)
            Image(systemName: "figure.stand")
                .font(.title)
        }
        .frame(width: 132, height: 132)
        .accessibilityHidden(true)
    }
}

#Preview { RadarFigure().appEnvironment() }
