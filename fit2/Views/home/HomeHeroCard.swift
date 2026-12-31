import SwiftUI

/// The main card at the top of Home. One picture and one main button, and both change with the state.
struct HomeHeroCard: View {
    let content: HomeCardContent
    let onButtonTap: () -> Void
    let onEditPlan: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .largeTitle) private var height: CGFloat = 344

    private var isDone: Bool { content.state == .done }
    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

    /// Orange means "start": also after finishing today, once the user chose another plan.
    private var isWorkoutWaiting: Bool { !isDone || content.summary == nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                header
                texts
                    .accessibilitySortPriority(2)
            }
            Spacer(minLength: 0)
            VStack(spacing: 8) {
                AppButton(verbatim: content.buttonTitle, kind: isWorkoutWaiting ? .primary : .secondary, action: onButtonTap)
                    .accessibilitySortPriority(1)
                if isLarge && content.canEditPlan {
                    AppButton(title: "عدّل الخطة", symbol: "pencil", kind: .secondary, action: onEditPlan)
                }
            }
        }
        .padding(20)
        // VoiceOver: the card, then its main button, then "edit the plan", although that one is drawn at the top.
        .accessibilityElement(children: .contain)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: isLarge ? nil : height)
        .background { background }
        .overlay { GlassEdge() }
        .clipShape(.rect(cornerRadius: .cardCorner))
    }

    // MARK: - Top line

    /// Where the workout stands, and the way to the plan. Very large text moves the button under the main one.
    private var header: some View {
        HStack(spacing: 8) {
            if let eyebrow = content.eyebrow { eyebrowLabel(eyebrow) }
            Spacer(minLength: 0)
            if content.canEditPlan && !isLarge { editButton }
        }
    }

    private func eyebrowLabel(_ eyebrow: String) -> some View {
        HStack(spacing: 8) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.footnote.weight(.black))
                    .foregroundStyle(.black)
                    .padding(6)
                    .background(Color(.softCream), in: .circle)
            }
            Text(eyebrow)
                .font(.body.weight(.bold))
                .foregroundStyle(Color(.softCream))
                .lineLimit(isLarge ? nil : 1)
                .minimumScaleFactor(0.6)
        }
        .accessibilityHidden(true)      // part of the card's own sentence
    }

    private var editButton: some View {
        Button(action: onEditPlan) {
            Label("عدّل الخطة", systemImage: "pencil")
                .font(.callout.weight(.bold))
                .lineLimit(1)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .background(.black.opacity(0.55), in: .capsule)
                .overlay { Capsule().strokeBorder(.white.opacity(0.24)) }
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .fixedSize()
    }

    // MARK: - Texts

    private var texts: some View {
        VStack(alignment: .leading, spacing: 2) {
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
        .accessibilityElement(children: .ignore)
        .spokenLabel(content.spokenText)    // exercise names are spoken in English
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
        GlassPanel(light: isDone ? Color(.softCream) : .brand, strength: isDone ? 0.3 : 0.9)
            .overlay(alignment: isDone ? .topTrailing : .bottomTrailing) {
                // Very large text needs the whole card.
                if !isLarge { picture }
            }
    }

    /// The person doing the next exercise, or the app's kettlebell after finishing.
    @ViewBuilder
    private var picture: some View {
        if let name = content.picture {
            ExerciseImage(name: name)
                .scaledToFit()
                .frame(maxWidth: 190, maxHeight: content.state == .inProgress ? 128 : 180, alignment: .bottom)
                .padding(.trailing, 24)
                .padding(.bottom, 88)       // above the button
                .accessibilityHidden(true)
        } else {
            Kettlebell(height: 206)
                .padding(.top, 74)          // under the "edit the plan" button
                .padding(.trailing, -46)
        }
    }
}

#Preview("لا خطة") {
    HomeHeroCard(content: HomeViewModel.preview(.noPlan).card, onButtonTap: {}, onEditPlan: {}).padding().appEnvironment()
}
#Preview("لم يبدأ") {
    HomeHeroCard(content: HomeViewModel.preview(.ready).card, onButtonTap: {}, onEditPlan: {}).padding().appEnvironment()
}
#Preview("في المنتصف") {
    HomeHeroCard(content: HomeViewModel.preview(.inProgress).card, onButtonTap: {}, onEditPlan: {}).padding().appEnvironment()
}
#Preview("أنهى") {
    HomeHeroCard(content: HomeViewModel.preview(.done).card, onButtonTap: {}, onEditPlan: {}).padding().appEnvironment()
}
#Preview("أنهى، ثم غيّر خطته") {
    let viewModel = HomeViewModel.preview(.done)
    viewModel.choosePlan(.lowerBody)
    return HomeHeroCard(content: viewModel.card, onButtonTap: {}, onEditPlan: {}).padding().appEnvironment()
}
#Preview("خط كبير جدًا") {
    ScrollView { HomeHeroCard(content: HomeViewModel.preview(.done).card, onButtonTap: {}, onEditPlan: {}) }
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
