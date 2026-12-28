import SwiftUI

/// The dark glass behind the Home card, with one soft light on the side of the picture.
/// "Reduce Transparency" turns it into a solid card.
struct GlassPanel: View {
    let light: Color
    var strength = 0.9

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        if reduceTransparency {
            Color(.cardBackground)
        } else {
            LinearGradient(colors: [.warmTop, .warmBottom], startPoint: .top, endPoint: .bottom)
                .overlay(alignment: .trailing) { glow }
        }
    }

    private var glow: some View {
        EllipticalGradient(colors: [light.opacity(strength), light.opacity(strength * 0.4), light.opacity(0)])
            .frame(width: 420, height: 400)
            .padding(.trailing, -110)
    }
}

/// The edge of the glass. It catches the light, and goes over the picture.
/// "Reduce Transparency" turns it into a white border.
struct GlassEdge: View {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    private let shape = RoundedRectangle(cornerRadius: .cardCorner)

    var body: some View {
        ZStack {
            if reduceTransparency {
                shape.strokeBorder(.white, lineWidth: 2)
            } else {
                shape.strokeBorder(shine(from: 0.05, to: 0.4), lineWidth: 8)
                shape.strokeBorder(shine(from: 0.3, to: 1), lineWidth: 1.5)
                shape.inset(by: 8).strokeBorder(shine(from: 0.08, to: 0.45), lineWidth: 1)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Bright in one corner, dim along the sides, and bright again in the opposite corner.
    private func shine(from dim: Double, to bright: Double) -> AngularGradient {
        let opacities = [bright, dim, dim, bright * 0.7, dim, dim, bright]
        return AngularGradient(colors: opacities.map { Color.white.opacity($0) }, center: .center, angle: .degrees(-128))
    }
}

#Preview {
    VStack(spacing: 20) {
        ForEach([Color.brand, Color(.softCream), .white], id: \.self) { light in
            GlassPanel(light: light, strength: light == .brand ? 0.9 : 0.3)
                .overlay { GlassEdge() }
                .clipShape(.rect(cornerRadius: .cardCorner))
                .frame(height: 200)
        }
    }
    .padding()
    .appEnvironment()
}
