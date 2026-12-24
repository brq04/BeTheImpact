import SwiftUI

/// Shown when the camera no longer sees the whole body. Counting is on hold.
struct LostFrameView: View {
    let onResume: () -> Void
    let onPause: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                InfoChip(text: "العدّ متوقف", symbol: "pause.fill")

                radar
                    .padding(.top, 24)

                VStack(spacing: 8) {
                    Text("لا أراك كاملًا")
                        .font(.title.weight(.bold))
                    Text("تراجع ببطء. النغمة ترتفع كلما اقتربت، وأقول «ممتاز، أراك» ثم أتابع العدّ.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                .accessibilityElement(children: .combine)

                InfoChip(text: "أوجّهك بالنغمة والصوت", symbol: "speaker.wave.2.fill", color: Color(.softCream))
            }
            .padding(.horizontal, 32)
            .padding(.top, 24)
            .frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                AppButton(title: "عدت، تابع", action: onResume)
                AppButton(title: "أوقف التمرين", kind: .secondary, action: onPause)
            }
            .padding()
        }
    }

    /// Rings around a figure. Decoration only.
    private var radar: some View {
        ZStack {
            Circle().strokeBorder(Color.brand.opacity(0.25), lineWidth: 1.5)
            Circle().strokeBorder(Color.brand.opacity(0.45), lineWidth: 1.5).padding(20)
            Circle().fill(Color.brand.opacity(0.2)).padding(40)
            Circle().strokeBorder(Color.brand, lineWidth: 1.5).padding(40)
            Image(systemName: "figure.stand")
                .font(.largeTitle)
        }
        .frame(width: 148, height: 148)
        .accessibilityHidden(true)
    }
}

#Preview {
    LostFrameView(onResume: {}, onPause: {})
        .appEnvironment()
}
