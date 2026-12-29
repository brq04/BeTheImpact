import SwiftUI

/// The kettlebell of the app's logo, without the words. Decoration only.
struct Kettlebell: View {
    let height: CGFloat
    var color: Color = .brand

    var body: some View {
        Image(.kettlebell)
            .resizable()
            .scaledToFit()
            .frame(height: height)
            .foregroundStyle(color)
            .rotationEffect(.degrees(-14))
            .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: 40) {
        Kettlebell(height: 160)
        Kettlebell(height: 160, color: Color(.secondaryFill))
    }
    .padding()
    .appEnvironment()
}
