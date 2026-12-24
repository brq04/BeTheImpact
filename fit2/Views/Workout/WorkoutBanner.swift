import SwiftUI

extension FeedbackTone {
    var color: Color {
        switch self {
        case .neutral: .brand
        case .success: Color(.successGreen)
        case .error: .red
        }
    }
}

/// The message at the top of the camera: what the app is saying right now.
struct WorkoutBanner: View {
    let text: String
    let symbol: String
    let tone: FeedbackTone

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .foregroundStyle(tone.color)
                .accessibilityHidden(true)
            Text(text)
        }
        .font(.headline)
        .multilineTextAlignment(.center)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: .capsule)
        .overlay {
            if tone != .neutral {
                Capsule().strokeBorder(tone.color, lineWidth: 1.5)
            }
        }
        .padding(.horizontal, 24)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: 16) {
        WorkoutBanner(text: "انزل قليلًا، باقي 4 درجات", symbol: "speaker.wave.2.fill", tone: .neutral)
        WorkoutBanner(text: "احتُسبت", symbol: "checkmark", tone: .success)
        WorkoutBanner(text: "ركبتاك مائلتان للداخل", symbol: "xmark", tone: .error)
    }
    .padding(.vertical)
    .appEnvironment()
}
