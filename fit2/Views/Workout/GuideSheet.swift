import SwiftUI

/// Guides the user to the right place over the camera: a big arrow, then the sentence.
/// Used before counting, and again when the body leaves the picture.
struct GuideSheet: View {
    let instruction: String
    let symbol: String
    let note: String
    let isLost: Bool
    let onRestartGuide: () -> Void
    let onPause: () -> Void
    var isExplaining = false
    var onSkipExplanation: () -> Void = {}

    @ScaledMetric(relativeTo: .largeTitle) private var scaledSize: CGFloat = 132
    private var symbolSize: CGFloat { min(scaledSize, 180) }

    var body: some View {
        VStack(spacing: 20) {
            bigSymbol
            sheet
        }
    }

    /// Understood without reading. Decoration only: the sentence says the same.
    private var bigSymbol: some View {
        Image(systemName: symbol)
            .resizable()
            .scaledToFit()
            .fontWeight(.bold)
            .foregroundStyle(.black)
            .padding(symbolSize * 0.26)
            .frame(width: symbolSize, height: symbolSize)
            .background(Color(.warmAmber), in: .circle)
            .accessibilityHidden(true)
    }

    private var sheet: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                if isLost {
                    Label("العدّ متوقف", systemImage: "pause.fill")
                        .font(.headline)
                        .foregroundStyle(Color(.warmAmber))
                }
                Text(instruction)
                    .font(.largeTitle.weight(.bold))
                Text(note)
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)

            if isLost {
                AppButton(title: "أوقف مؤقتًا", symbol: "pause.fill", kind: .secondary, action: onPause)
            } else {
                if isExplaining {
                    AppButton(title: "تخطّي الشرح", symbol: "forward.fill", action: onSkipExplanation)
                }
                AppButton(title: "أعد التوجيه", symbol: "arrow.counterclockwise", kind: .secondary, action: onRestartGuide)
            }
        }
        .padding(20)
        .background(.ultraThinMaterial, in: .rect(cornerRadius: .sheetCorner))
    }
}

#Preview("التوجيه") { GuideSheet.preview("تحرك خطوة صغيرة إلى يمينك.") }
#Preview("أول جملة") { GuideSheet.preview(CoachText.intro) }
#Preview("الشرح شغّال") { GuideSheet.preview(CoachText.intro, isExplaining: true) }
#Preview("خارج الإطار") { GuideSheet.preview("ابتعد خطوة إلى الخلف.", isLost: true) }
#Preview("خط كبير جدًا") {
    ScrollView { GuideSheet.preview("اقترب خطوة إلى الأمام.") }.dynamicTypeSize(.accessibility3)
}

private extension GuideSheet {
    static func preview(_ instruction: String, isLost: Bool = false, isExplaining: Bool = false) -> some View {
        let viewModel = TrainingViewModel.preview(isLost ? .lostFrame : .positioning)
        return GuideSheet(instruction: instruction, symbol: CoachText.symbol(for: instruction),
                          note: viewModel.guideNote, isLost: isLost, onRestartGuide: {}, onPause: {},
                          isExplaining: isExplaining)
            .padding(8)
            .appEnvironment()
    }
}
