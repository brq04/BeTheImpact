import SwiftUI

/// A straight bar split into equal parts, one per exercise or per rep.
struct SegmentedBar: View {
    let total: Int
    let done: Int
    var color: Color = .brand
    var height: CGFloat = 6

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<max(total, 1), id: \.self) { index in
                Capsule()
                    .fill(index < done ? color : Color.white.opacity(0.2))
                    .frame(height: height)
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    VStack(spacing: 24) {
        SegmentedBar(total: 3, done: 0)
        SegmentedBar(total: 3, done: 1)
        SegmentedBar(total: 3, done: 3, color: Color(.successGreen))
        SegmentedBar(total: 12, done: 8, height: 10)
    }
    .padding()
    .appEnvironment()
}
