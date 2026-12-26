import SwiftUI

/// Line drawing of a generic gym machine.
struct MachineSilhouette: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width / 202, rect.height / 142)
        let dx = rect.midX - 101 * scale
        let dy = rect.midY - 71 * scale
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: dx + x * scale, y: dy + (y + 2) * scale)
        }
        var path = Path()
        path.addLines([p(0, 138), p(202, 138)])
        path.addLines([p(22, 138), p(61, 57), p(131, 57), p(151, 138)])
        path.addLines([p(61, 57), p(50, 27), p(19, 27)])
        path.addLines([p(131, 57), p(160, 7), p(191, 7), p(191, 73), p(171, 77)])
        path.addLines([p(80, 87), p(131, 87), p(131, 117), p(80, 117), p(80, 87)])
        path.addEllipse(in: CGRect(origin: p(179, 0), size: CGSize(width: 14 * scale, height: 14 * scale)))
        return path
    }
}

struct MachineSilhouetteView: View {
    var body: some View {
        MachineSilhouette()
            .stroke(Color(white: 0.72), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            .environment(\.layoutDirection, .leftToRight)
            .accessibilityHidden(true)
    }
}

/// Four orange corners drawn around the camera picture.
struct MachineFrameCorners: Shape {
    func path(in rect: CGRect) -> Path {
        let radius: CGFloat = 20
        let length: CGFloat = 42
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
