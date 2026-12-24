import SwiftUI

/// Nested half-circle gauges in the app colors. They fill from the right.
struct ActivityArcs: View {
    struct Arc: Identifiable {
        let id = UUID()
        let progress: Double    // 0–1
        let color: Color
    }

    let arcs: [Arc]

    @ScaledMetric(relativeTo: .headline) private var scaledSize: CGFloat = 140
    private var size: CGFloat { min(scaledSize, 240) }      // never wider than the card
    private let lineWidth: CGFloat = 12
    private let spacing: CGFloat = 5

    var body: some View {
        ZStack {
            ForEach(Array(arcs.enumerated()), id: \.element.id) { index, arc in
                half(1)
                    .stroke(arc.color.opacity(0.25), style: strokeStyle)
                    .padding(inset(for: index))
                half(arc.progress)
                    .stroke(arc.color, style: strokeStyle)
                    .padding(inset(for: index))
            }
        }
        .frame(width: size, height: size)
        .frame(height: size / 2 + lineWidth, alignment: .top)
        .clipped()
        .scaleEffect(x: -1)
        .accessibilityHidden(true)
    }

    private var strokeStyle: StrokeStyle {
        StrokeStyle(lineWidth: lineWidth, lineCap: .round)
    }

    private func inset(for index: Int) -> CGFloat {
        CGFloat(index) * (lineWidth + spacing) + lineWidth / 2
    }

    private func half(_ progress: Double) -> some Shape {
        Circle()
            .trim(from: 0, to: 0.5 * min(max(progress, 0.001), 1))
            .rotation(.degrees(180))
    }
}

#Preview {
    ActivityArcs(arcs: [
        .init(progress: 0.6, color: .brand),
        .init(progress: 0.4, color: Color(.warmAmber)),
        .init(progress: 0.85, color: Color(.softCream))
    ])
    .padding()
    .appEnvironment()
}
