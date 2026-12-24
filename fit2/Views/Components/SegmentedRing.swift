import SwiftUI

/// A ring split into equal segments. Not used in Home anymore: kept for the workout screen (reps).
struct SegmentedRing: View {
    let total: Int
    let done: Int
    var lineWidth: CGFloat = 7
    var color: Color = .brand

    private let gap = 0.012

    var body: some View {
        ZStack {
            ForEach(0..<max(total, 1), id: \.self) { index in
                Circle()
                    .trim(from: start(of: index) + gap, to: start(of: index + 1) - gap)
                    .stroke(index < done ? color : Color.white.opacity(0.12),
                            style: StrokeStyle(lineWidth: lineWidth, lineCap: .butt))
            }
        }
        .rotationEffect(.degrees(-90))
        .padding(lineWidth / 2)
        .accessibilityHidden(true)
    }

    private func start(of index: Int) -> Double {
        Double(index) / Double(max(total, 1))
    }
}

#Preview {
    SegmentedRing(total: 12, done: 9, lineWidth: 12)
        .frame(width: 180, height: 180)
        .padding()
        .appEnvironment()
}
