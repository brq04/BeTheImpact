import SwiftUI

/// Two half circles, one inside the other. They fill from the leading side: the right in Arabic.
/// Decoration only: the card always writes the same numbers.
struct ActivityArcs: View {
    let outer: Double       // 0–1
    let inner: Double       // 0–1

    @ScaledMetric(relativeTo: .headline) private var scaledWidth: CGFloat = 132
    private var width: CGFloat { min(scaledWidth, 240) }        // never wider than the card
    private var lineWidth: CGFloat { width * 0.114 }

    var body: some View {
        ZStack(alignment: .bottom) {
            arc(outer, color: .brand, width: width)
            arc(inner, color: Color(.softCream), width: width - lineWidth * 2.54)     // the line and a small gap, twice
        }
        .padding(.bottom, lineWidth / 2)        // the round ends
        .accessibilityHidden(true)
    }

    private func arc(_ progress: Double, color: Color, width: CGFloat) -> some View {
        ZStack {
            HalfCircle(lineWidth: lineWidth)
                .stroke(Color.white.opacity(0.12), style: style)
            if progress > 0 {
                HalfCircle(progress: min(progress, 1), lineWidth: lineWidth)
                    .stroke(color, style: style)
            }
        }
        .frame(width: width, height: width / 2)
    }

    private var style: StrokeStyle { StrokeStyle(lineWidth: lineWidth, lineCap: .round) }
}

/// The upper half of a circle, drawn from the left. SwiftUI mirrors a shape in Arabic, so there it starts from the right.
private struct HalfCircle: Shape {
    var progress: Double = 1
    let lineWidth: CGFloat

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.addArc(center: CGPoint(x: rect.midX, y: rect.maxY),
                        radius: (rect.width - lineWidth) / 2,
                        startAngle: .degrees(180), endAngle: .degrees(180 + 180 * progress), clockwise: false)
        }
    }
}

#Preview {
    VStack(spacing: 32) {
        ActivityArcs(outer: 0, inner: 0)
        ActivityArcs(outer: 0.44, inner: 0.95)
        ActivityArcs(outer: 1, inner: 1)
    }
    .padding()
    .appEnvironment()
}

#Preview("بالإنجليزية، من اليسار") {
    ActivityArcs(outer: 0.44, inner: 0.95)
        .padding()
        .appEnvironment()
        .environment(\.layoutDirection, .leftToRight)
}
