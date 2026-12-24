import SwiftUI

/// The glass sheet over the camera while it guides the user to the right place.
/// Used before counting, and again when the body leaves the picture.
struct GuideSheet: View {
    let instruction: String
    let note: String
    let isLost: Bool
    let onRestartGuide: () -> Void
    let onPause: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Label(isLost ? "العدّ متوقف" : "أوجّهك الآن",
                      systemImage: isLost ? "pause.fill" : "figure.stand")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(.warmAmber))
                Text(instruction)
                    .font(.title2.weight(.bold))
                Text(note)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)

            if isLost {
                AppButton(title: "أوقف مؤقتًا", symbol: "pause.fill", kind: .secondary, action: onPause)
            } else {
                AppButton(title: "أعد التوجيه", symbol: "arrow.counterclockwise", kind: .secondary, action: onRestartGuide)
            }
        }
        .padding(20)
        .background(.ultraThinMaterial, in: .rect(cornerRadius: 36))
    }
}

#Preview("التوجيه") {
    let viewModel = TrainingViewModel.preview(.positioning)
    return GuideSheet(instruction: viewModel.instruction, note: viewModel.guideNote, isLost: viewModel.isLost,
                      onRestartGuide: {}, onPause: {})
        .padding(8)
        .appEnvironment()
}

#Preview("خارج الإطار") {
    let viewModel = TrainingViewModel.preview(.lostFrame)
    return GuideSheet(instruction: viewModel.instruction, note: viewModel.guideNote, isLost: viewModel.isLost,
                      onRestartGuide: {}, onPause: {})
        .padding(8)
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    let viewModel = TrainingViewModel.preview(.positioning)
    return ScrollView {
        GuideSheet(instruction: viewModel.instruction, note: viewModel.guideNote, isLost: viewModel.isLost,
                   onRestartGuide: {}, onPause: {})
    }
    .appEnvironment()
    .dynamicTypeSize(.accessibility3)
}
