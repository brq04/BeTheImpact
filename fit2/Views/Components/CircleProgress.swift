import SwiftUI

/// A plain ring that fills up. Decoration only: the screen always writes the same number.
struct CircleProgress: View {
    let progress: Double        // 0–1
    var lineWidth: CGFloat = 10
    var color: Color = .brand

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.12), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(lineWidth / 2)
        .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: 24) {
        CircleProgress(progress: 0.3)
        CircleProgress(progress: 0.85, lineWidth: 6, color: Color(.successGreen))
    }
    .frame(height: 140)
    .padding()
    .appEnvironment()
}
