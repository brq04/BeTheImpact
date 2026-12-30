import SwiftUI

/// The main card at the top of Home. One picture and one button, and both change with the state.
struct HomeHeroCard: View {
    let content: HomeCardContent
    let onButtonTap: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .largeTitle) private var height: CGFloat = 336

    private var isDone: Bool { content.state == .done }
    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            texts
            Spacer(minLength: 0)
            AppButton(verbatim: content.buttonTitle, kind: isDone ? .secondary : .primary, action: onButtonTap)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: isLarge ? nil : height)
        .background { background }
        .overlay { GlassEdge() }
        .clipShape(.rect(cornerRadius: .cardCorner))
    }

    // MARK: - Texts

    private var texts: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let eyebrow = content.eyebrow {
                HStack(spacing: 8) {
                    if let symbol {
                        Image(systemName: symbol)
                            .font(.footnote.weight(.black))
                            .foregroundStyle(.black)
                            .padding(6)
                            .background(Color(.softCream), in: .circle)
                            .accessibilityHidden(true)
                    }
                    Text(eyebrow)
                        .font(.body.weight(.bold))
                        .foregroundStyle(Color(.softCream))
                }
            }

            title

            ForEach(content.lines, id: \.self) { line in
                Text(line)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.78))
            }

            if let summary = content.summary {
                ScoreText(summary: summary, size: 86)
            }
        }
        .padding(.trailing, isDone && !isLarge ? 110 : 0)       // the kettlebell is there
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// A name too long for one line leaves "well done" on its own. VoiceOver still says the name.
    private var title: some View {
        ViewThatFits(in: .horizontal) {
            Text(content.title)
                .lineLimit(1)
            Text(content.shortTitle ?? content.title)
        }
        .font(.largeTitle.weight(.heavy))
        .accessibilityElement(children: .ignore)
        .spokenLabel(content.title)  // تعديل: أسماء التمارين تنقال بالإنقليزي
    }

    private var symbol: String? {
        switch content.state {
        case .inProgress: "pause.fill"
        case .done: "checkmark"
        case .noPlan, .ready: nil
        }
    }

    // MARK: - Picture

    private var background: some View {
        GlassPanel(light: light, strength: content.state == .ready || content.state == .inProgress ? 0.9 : 0.3)
            .overlay(alignment: isDone ? .topTrailing : .bottomTrailing) {
                // Very large text needs the whole card.
                if !isLarge { picture }
            }
    }

    private var light: Color {
        switch content.state {
        case .noPlan: .white
        case .ready, .inProgress: .brand
        case .done: Color(.softCream)
        }
    }

    /// The person doing the next exercise, or the app's kettlebell after finishing.
    @ViewBuilder
    private var picture: some View {
        if let name = content.picture {
            ExerciseImage(name: name)
                .scaledToFit()
                .frame(maxWidth: 190, maxHeight: content.state == .inProgress ? 140 : 186, alignment: .bottom)
                .padding(.trailing, 24)
                .padding(.bottom, 88)       // above the button
                .accessibilityHidden(true)
        } else {
            Kettlebell(height: 262)
                .padding(.top, 8)
                .padding(.trailing, -66)
        }
    }
}

#Preview("لا خطة") {
    HomeHeroCard(content: HomeViewModel.preview(.noPlan).card, onButtonTap: {}).padding().appEnvironment()
}
#Preview("لم يبدأ") {
    HomeHeroCard(content: HomeViewModel.preview(.ready).card, onButtonTap: {}).padding().appEnvironment()
}
#Preview("في المنتصف") {
    HomeHeroCard(content: HomeViewModel.preview(.inProgress).card, onButtonTap: {}).padding().appEnvironment()
}
#Preview("أنهى") {
    HomeHeroCard(content: HomeViewModel.preview(.done).card, onButtonTap: {}).padding().appEnvironment()
}
#Preview("أنهى، ثم غيّر خطته") {
    let viewModel = HomeViewModel.preview(.done)
    viewModel.choosePlan(.lowerBody)
    return HomeHeroCard(content: viewModel.card, onButtonTap: {}).padding().appEnvironment()
}
#Preview("خط كبير جدًا") {
    ScrollView { HomeHeroCard(content: HomeViewModel.preview(.done).card, onButtonTap: {}) }
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
