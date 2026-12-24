import SwiftUI

/// Shown when the camera no longer sees the whole body. Counting is on hold.
struct LostFrameView: View {
    let onResume: () -> Void
    let onPause: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                InfoChip(text: "العدّ متوقف", symbol: "pause.fill")

                RadarFigure()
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
                .accessibilityAddTraits(.isHeader)

                InfoChip(text: "أوجّهك بالنغمة والصوت", symbol: "speaker.wave.2.fill", color: Color(.softCream))
            }
            .padding(.horizontal, 32)
            .padding(.top, 24)
            .frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                AppButton(title: "عدت إلى مكاني، تابع", action: onResume)
                AppButton(title: "أوقف مؤقتًا", kind: .secondary, action: onPause)
            }
            .padding()
        }
    }
}

#Preview {
    LostFrameView(onResume: {}, onPause: {})
        .appEnvironment()
}
