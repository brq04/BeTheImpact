import SwiftUI
import Vision

struct PoseOverlay: View {
    let joints: [PoseJoint: Joint]
    let videoAspect: CGFloat
    let threshold: Float = 0.3

    private let bones: [(PoseJoint, PoseJoint)] = [
        (.leftShoulder, .rightShoulder), (.leftShoulder, .leftElbow), (.leftElbow, .leftWrist),
        (.rightShoulder, .rightElbow), (.rightElbow, .rightWrist),
        (.leftShoulder, .leftHip), (.rightShoulder, .rightHip), (.leftHip, .rightHip),
        (.leftHip, .leftKnee), (.leftKnee, .leftAnkle),
        (.rightHip, .rightKnee), (.rightKnee, .rightAnkle)
    ]

    var body: some View {
        GeometryReader { geo in
            // Same area the image uses (aspect-fit)
            let w = min(geo.size.width, geo.size.height * videoAspect)
            let h = w / videoAspect
            let ox = (geo.size.width - w) / 2
            let oy = (geo.size.height - h) / 2

            let pos: (CGPoint) -> CGPoint = { p in
                CGPoint(x: ox + p.x * w, y: oy + (1 - p.y) * h)
            }

            ZStack {
                ForEach(0..<bones.count, id: \.self) { i in
                    let (a, b) = bones[i]
                    if let ja = joints[a], let jb = joints[b] {
                        Path { path in
                            path.move(to: pos(ja.point))
                            path.addLine(to: pos(jb.point))
                        }
                        .stroke(min(ja.confidence, jb.confidence) >= threshold ? Color.green : Color.red,
                                lineWidth: 3)
                    }
                }
                ForEach(Array(joints.keys), id: \.self) { name in
                    if let j = joints[name] {
                        Circle()
                            .fill(j.confidence >= threshold ? Color.green : Color.red)
                            .frame(width: 10, height: 10)
                            .position(pos(j.point))
                    }
                }
            }
        }
    }
}
