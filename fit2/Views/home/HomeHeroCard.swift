import SwiftUI

/// The glass card at the top of Home. The only part that changes with the state.
struct HomeHeroCard: View {
    let content: HomeCardContent
    let progressText: String
    let onButtonTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            texts
            if content.exercisesTotal > 0 {
                progress
            }
            button
        }
        .padding(20)
        .background(.ultraThinMaterial, in: .rect(cornerRadius: 32))
        .background(alignment: .leading) { warmLight }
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

    private var button: some View {
        Button(action: onButtonTap) {
            Label(content.buttonTitle, systemImage: content.buttonSymbol)
                .font(.headline)
                .foregroundStyle(content.isPrimaryButton ? .black : .white)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        .tint(content.isPrimaryButton ? Color.brand : Color(.secondaryFill))
    }

    /// One soft orange light behind the glass. Decoration only.
    private var warmLight: some View {
        Circle()
            .fill(Color.brand)
            .frame(width: 240, height: 240)
            .blur(radius: 70)
            .opacity(content.isPrimaryButton ? 0.7 : 0.35)
            .accessibilityHidden(true)
    }
}

#Preview("لا جدول") {
    HomeHeroCard(content: HomeViewModel.preview(.noSchedule).card, progressText: "", onButtonTap: {})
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
