import SwiftUI

/// The main card at the top of Home. The only part that changes with the state.
struct HomeHeroCard: View {
    let content: HomeCardContent
    let progressText: String
    let onButtonTap: () -> Void
    var onSecondButtonTap: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            texts
            if content.exercisesTotal > 0 {
                progress
            }
            buttons
        }
        .padding(20)
        .background(alignment: .leading) { warmLight }
        .background(Color(.cardBackground))
        .clipShape(.rect(cornerRadius: .cardCorner))
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                if content.isSuccess {
                    Image(systemName: "checkmark")
                        .accessibilityHidden(true)
                }
                Text(content.eyebrow)
            }
            .font(.footnote.weight(.bold))
            .foregroundStyle(content.isSuccess ? Color(.successGreen) : Color(.softCream))

            Text(content.title)
                .font(.title.weight(.heavy))
            Text(content.detail)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private var progress: some View {
        HStack(spacing: 10) {
            SegmentedBar(total: content.exercisesTotal,
                         done: content.exercisesDone,
                         color: content.isSuccess ? Color(.successGreen) : .brand)
            Text(progressText)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(progressText)
    }

    private var buttons: some View {
        VStack(spacing: 8) {
            AppButton(verbatim: content.buttonTitle, symbol: content.buttonSymbol,
                      kind: content.isPrimaryButton ? .primary : .secondary, action: onButtonTap)
            if let title = content.secondButtonTitle {
                AppButton(verbatim: title, symbol: "list.bullet", kind: .secondary, action: onSecondButtonTap)
            }
        }
    }

    /// One soft orange light inside the card. Decoration only.
    private var warmLight: some View {
        Circle()
            .fill(Color.brand)
            .frame(width: 240, height: 240)
            .blur(radius: 70)
            .opacity(content.isPrimaryButton ? 0.3 : 0.15)
            .accessibilityHidden(true)
    }
}

#Preview("لا خطة") {
    HomeHeroCard(content: HomeViewModel.preview(.noPlan).card, progressText: "", onButtonTap: {})
        .padding()
        .appEnvironment()
}

#Preview("في المنتصف") {
    let viewModel = HomeViewModel.preview(.inProgress)
    return HomeHeroCard(content: viewModel.card, progressText: viewModel.progressText, onButtonTap: {})
        .padding()
        .appEnvironment()
}

#Preview("أنهى") {
    let viewModel = HomeViewModel.preview(.done)
    return HomeHeroCard(content: viewModel.card, progressText: viewModel.progressText, onButtonTap: {})
        .padding()
        .appEnvironment()
}
