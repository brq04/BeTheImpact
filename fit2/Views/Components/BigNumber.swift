import SwiftUI

/// A number the user reads from two metres away, so it is bigger than the text styles.
/// It still grows with the text size from Settings, up to what fits the screen.
struct BigNumber: View {
    let number: Int
    let color: Color

    @ScaledMetric private var size: CGFloat
    private let largest: CGFloat

    init(_ number: Int, size: CGFloat, color: Color = .white) {
        self.number = number
        self.color = color
        largest = size * 1.4
        _size = ScaledMetric(wrappedValue: size, relativeTo: .largeTitle)
    }

    var body: some View {
        Text(number.arabic)
            .font(.system(size: min(size, largest), weight: .bold))
            .monospacedDigit()
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.4)
    }
}

#Preview {
    VStack {
        BigNumber(8, size: 120)
        BigNumber(12, size: 120, color: Color(.successGreen))
    }
    .appEnvironment()
}

#Preview("خط كبير جدًا") {
    BigNumber(12, size: 120)
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
