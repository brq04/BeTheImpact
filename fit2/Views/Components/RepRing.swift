import SwiftUI

/// The rep counter: a segmented ring with the number inside.
struct RepRing: View {
    let done: Int
    let total: Int
    let label: String        // read by VoiceOver
    var color: Color = .brand

    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 116

    var body: some View {
        ZStack {
            SegmentedRing(total: total, done: done, lineWidth: 9, color: color)

            VStack(spacing: 0) {
                Text(done.arabic)
                    .font(.largeTitle.weight(.bold))
                    .monospacedDigit()
                Text("من \(total.arabic)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(20)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }
}

#Preview {
    HStack(spacing: 24) {
        RepRing(done: 8, total: 12, label: "العدّة 8 من 12")
        RepRing(done: 9, total: 12, label: "العدّة 9 من 12", color: Color(.successGreen))
    }
    .padding()
    .appEnvironment()
}
