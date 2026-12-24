import SwiftUI

/// The body from one side, with the working muscles lit in orange.
/// Decoration only: the screen always writes the muscle names too.
struct BodyFigure: View {
    let side: BodySide
    var muscles: [Muscle] = []

    var body: some View {
        Image(side.imageName)
            .resizable()
            .scaledToFit()
            .overlay {
                GeometryReader { proxy in
                    let scale = proxy.size.width / side.imageSize.width
                    ForEach(Array(spots.enumerated()), id: \.offset) { _, spot in
                        light
                            .frame(width: spot.width * scale, height: spot.height * scale)
                            .position(x: spot.midX * scale, y: spot.midY * scale)
                    }
                }
            }
            .compositingGroup()
            .blendMode(.lighten)        // hides the black around the body
            .environment(\.layoutDirection, .leftToRight)
            .accessibilityHidden(true)
    }

    private var spots: [CGRect] { muscles.flatMap { $0.spots(on: side) } }

    private var light: some View {
        ZStack {
            Ellipse().fill(Color.brand).blendMode(.color)
            Ellipse().fill(Color.brand).blendMode(.overlay).opacity(0.6)
        }
        .blur(radius: 6)
    }
}

/// Front and back next to each other, for cards.
struct BodyPair: View {
    var muscles: [Muscle] = []

    var body: some View {
        HStack(spacing: 4) {
            BodyFigure(side: .front, muscles: muscles)
            BodyFigure(side: .back, muscles: muscles)
        }
    }
}

#Preview("سكوات") {
    HStack {
        ForEach(BodySide.allCases) { side in
            BodyFigure(side: side, muscles: [.quads, .glutes, .abs])
        }
    }
    .padding()
    .appEnvironment()
}

#Preview("بدون عضلات") {
    BodyPair()
        .frame(height: 160)
        .appEnvironment()
}
