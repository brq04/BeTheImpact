import SwiftUI

extension FeedbackTone {
    var color: Color {
        switch self {
        case .neutral: .white
        case .success: Color(.successGreen)
        case .error: .red
        }
    }
}

/// What just happened, big enough to notice from where the user exercises.
struct WorkoutBanner: View {
    let text: String
    let symbol: String
    let tone: FeedbackTone

    private var isFilled: Bool { tone != .neutral }

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(isFilled ? .largeTitle.weight(.heavy) : .headline)
                .accessibilityHidden(true)
            Text(text)
                .font(isFilled ? .largeTitle.weight(.bold) : .headline)
        }
        .foregroundStyle(isFilled ? Color.black : Color.white)
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(isFilled ? AnyShapeStyle(tone.color) : AnyShapeStyle(.ultraThinMaterial),
                    in: .rect(cornerRadius: .cardCorner))
        .padding(.horizontal, 24)
        .accessibilityElement(children: .combine)
    }
}

/// Green or red all around the screen, for one rep.
struct ToneFrame: View {
    let tone: FeedbackTone

    var body: some View {
        if tone != .neutral {
            RoundedRectangle(cornerRadius: 52)      // follows the edge of the phone, not a card
                .strokeBorder(tone.color, lineWidth: 12)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        WorkoutBanner(text: "احتُسبت", symbol: "checkmark", tone: .success)
        WorkoutBanner(text: "انزل أكثر", symbol: "xmark", tone: .error)
        WorkoutBanner(text: "لم أرَ الحركة جيدًا", symbol: "eye", tone: .neutral)
    }
    .frame(maxHeight: .infinity)
    .overlay { ToneFrame(tone: .success) }
    .appEnvironment()
}

#Preview("خط كبير جدًا") {
    WorkoutBanner(text: "انزل أكثر", symbol: "xmark", tone: .error)
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
