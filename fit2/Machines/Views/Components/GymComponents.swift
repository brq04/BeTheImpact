import SwiftUI
import Combine
import UIKit
import CoreImage
import CoreText
@preconcurrency import CoreML
@preconcurrency import Vision
@preconcurrency import AVFoundation

struct FrameCorners: Shape {
    func path(in rect: CGRect) -> Path {
        let radius: CGFloat = .cardCorner
        let length: CGFloat = 40
        let corners: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (rect.minX, rect.minY, 1, 1), (rect.maxX, rect.minY, -1, 1),
            (rect.minX, rect.maxY, 1, -1), (rect.maxX, rect.maxY, -1, -1)
        ]
        var path = Path()
        for (x, y, sx, sy) in corners {
            path.move(to: CGPoint(x: x, y: y + length * sy))
            path.addLine(to: CGPoint(x: x, y: y + radius * sy))
            path.addQuadCurve(to: CGPoint(x: x + radius * sx, y: y), control: CGPoint(x: x, y: y))
            path.addLine(to: CGPoint(x: x + length * sx, y: y))
        }
        return path
    }
}

struct MachineImage: View {
    let name: String
    let height: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    init(name: String, height: CGFloat) {
        self.name = name
        self.height = height
    }

    var body: some View {
        ZStack {
            RadialGradient(colors: [Color(white: 0.96), Color(red: 0.90, green: 0.90, blue: 0.905), Color(white: 0.84)],
                           center: .center, startRadius: 10, endRadius: 260)
            Image(name)
                .resizable()
                .scaledToFit()
                .padding(.vertical, 18)
                .blendMode(.multiply)
        }
        .compositingGroup()
        .frame(maxWidth: .infinity)
        .frame(height: typeSize.isAccessibilitySize ? 170 : height)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .accessibilityHidden(true)
    }
}
