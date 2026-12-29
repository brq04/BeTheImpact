import SwiftUI

/// The reps of one set: a ring with one part for each rep, and the number inside.
struct RepRing: View {
    let done: Int
    let total: Int
    let label: String        // read by VoiceOver

    @ScaledMetric(relativeTo: .largeTitle) private var scaledSize: CGFloat = 200
    private var size: CGFloat { min(scaledSize, 280) }      // never wider than the screen

    var body: some View {
        ZStack {
            SegmentedRing(total: total, done: done, lineWidth: 12)

            VStack(spacing: 0) {
                BigNumber(done, size: 88)
                Text("من \(total.arabic)")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            .padding(28)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }
}

#Preview {
    RepRing(done: 8, total: 12, label: "العدّة 8 من 12")
        .padding()
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    RepRing(done: 12, total: 12, label: "العدّة 12 من 12")
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
