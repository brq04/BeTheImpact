import SwiftUI

/// The user's card: their name and three totals. Orange once they trained, dark before that.
/// Very large text gets the same words in a plain card.
struct ProfileCard: View {
    let name: String
    let totals: ProfileTotals

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isEmpty: Bool { totals.workouts == 0 }
    private var ink: Color { isEmpty ? .white : .black }

    var body: some View {
        content
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spokenText)
    }

    @ViewBuilder
    private var content: some View {
        if dynamicTypeSize.isAccessibilitySize {
            plainCard
        } else {
            shapedCard
        }
    }

    // MARK: - Card

    private var shapedCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Spacer()
            nameText
                .font(.largeTitle.weight(.heavy))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Rectangle()
                .fill(ink.opacity(0.5))
                .frame(height: 1)
            if isEmpty { emptyText } else { stats }
        }
        .foregroundStyle(ink)
        .padding(.horizontal, 28)
        .padding(.bottom, 64)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(alignment: .topTrailing) {
            Kettlebell(height: 290, color: isEmpty ? .white.opacity(0.08) : .black.opacity(0.1))
                .padding(.top, 24)
                .padding(.trailing, -70)
        }
        .background(isEmpty ? Color(.cardBackground) : Color.brand)
        .clipShape(BadgeShape())
        .overlay { edge }
        .aspectRatio(326 / 430, contentMode: .fit)
        .frame(maxWidth: 290)
    }

    /// A rim that catches the light, like a card held in the hand.
    private var edge: some View {
        ZStack {
            BadgeShape().inset(by: 3).stroke(rim.opacity(isEmpty ? 0.35 : 0.8), lineWidth: 6)
            BadgeShape().stroke(rim, lineWidth: 1.5)
        }
        .clipShape(BadgeShape())
        .accessibilityHidden(true)
    }

    private var rim: LinearGradient {
        let dim: Color = isEmpty ? .white.opacity(0.15) : Color(.softCream).opacity(0.45)
        return LinearGradient(colors: [.white, dim, dim, .white], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private var nameText: Text { Text(name.isEmpty ? String(localized: "بطاقتك") : name) }

    private var emptyText: some View {
        Text("بطاقتك تمتلئ بعد أول تمرين.")
            .font(.callout.weight(.semibold))
    }

    private var stats: some View {
        HStack(alignment: .top, spacing: 8) {
            stat(totals.workouts, totals.workouts.word(.workout))
            stat(totals.correctReps, totals.correctReps.word(.correctRep))
            stat(totals.minutes, totals.minutes.word(.minute))
        }
    }

    private func stat(_ value: Int, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value.arabic)
                .font(.title2.weight(.heavy))
                .monospacedDigit()
            Text(label)
                .font(.footnote.weight(.bold))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Very large text

    private var plainCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            nameText
                .font(.largeTitle.weight(.heavy))
            if isEmpty {
                emptyText
            } else {
                ForEach(spokenTotals, id: \.self) { Text($0).font(.title2.weight(.bold)) }
            }
        }
        .foregroundStyle(ink)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isEmpty ? Color(.cardBackground) : Color.brand, in: .rect(cornerRadius: .cardCorner))
    }

    // MARK: - VoiceOver

    private var spokenTotals: [String] {
        [totals.workouts.counted(.exercise), totals.correctReps.counted(.correctRep), totals.minutes.counted(.minute)]
    }

    private var spokenText: String {
        let title = name.isEmpty ? String(localized: "بطاقتك") : String(localized: "بطاقة \(name)")
        let rest = isEmpty ? [String(localized: "بطاقتك تمتلئ بعد أول تمرين.")] : spokenTotals
        return ([title] + rest).joined(separator: ". ")
    }
}

/// A rounded card with a soft point at the bottom.
struct BadgeShape: InsettableShape {
    var insetAmount: CGFloat = 0

    func inset(by amount: CGFloat) -> BadgeShape { BadgeShape(insetAmount: insetAmount + amount) }

    func path(in rect: CGRect) -> Path {
        let rect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let corner = rect.width * 0.115
        let shoulder = rect.maxY - rect.height * 0.1       // where the sides end and the point starts
        let tip = CGPoint(x: rect.midX, y: rect.maxY)

        var path = Path()
        path.move(to: CGPoint(x: rect.minX + corner, y: rect.minY))
        path.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.minY),
                    tangent2End: CGPoint(x: rect.maxX, y: shoulder), radius: corner)
        path.addArc(tangent1End: CGPoint(x: rect.maxX, y: shoulder), tangent2End: tip, radius: corner * 0.8)
        path.addArc(tangent1End: tip, tangent2End: CGPoint(x: rect.minX, y: shoulder), radius: corner)
        path.addArc(tangent1End: CGPoint(x: rect.minX, y: shoulder),
                    tangent2End: CGPoint(x: rect.minX, y: rect.minY), radius: corner * 0.8)
        path.addArc(tangent1End: CGPoint(x: rect.minX, y: rect.minY),
                    tangent2End: CGPoint(x: rect.maxX, y: rect.minY), radius: corner)
        path.closeSubpath()
        return path
    }
}

#Preview("لديه تمارين") {
    ProfileCard(name: "نورة", totals: ProfileTotals(workouts: 9, correctReps: 734, minutes: 126)).padding().appEnvironment()
}
#Preview("قبل أول تمرين") { ProfileCard(name: "نورة", totals: ProfileTotals()).padding().appEnvironment() }
#Preview("اسم طويل وأرقام كبيرة") {
    ProfileCard(name: "عبدالرحمن", totals: ProfileTotals(workouts: 148, correctReps: 12640, minutes: 2310)).padding().appEnvironment()
}
#Preview("خط كبير جدًا") {
    ProfileCard(name: "نورة", totals: ProfileTotals(workouts: 9, correctReps: 734, minutes: 126))
        .padding()
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
