import Foundation
import Vision

typealias PoseJoint = VNHumanBodyPoseObservation.JointName

enum SquatPhase: String { case standing, descending, bottom, ascending }

struct SquatState {
    var phase: SquatPhase = .standing
    var reps = 0
    var kneeAngle: Double? = nil
    var hipAngle: Double? = nil
    var message: String? = nil
}

final class SquatAnalyzer {
    // Starting thresholds in degrees; tune by testing
    private let standingAngle = 160.0
    private let startAngle = 150.0
    private let depthAngle = 100.0      // knee angle needed to count a rep
    private let hysteresis = 15.0
    private let minConfidence: Float = 0.3
    private let alpha = 0.3             // smoothing factor

    private var smoothed: Double?
    private var lowest = 180.0
    private var state = SquatState()
    private var flash: (text: String, until: Date)?

    func angle(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, aspect: CGFloat) -> Double {
        let v1 = CGVector(dx: (a.x - b.x) * aspect, dy: a.y - b.y)
        let v2 = CGVector(dx: (c.x - b.x) * aspect, dy: c.y - b.y)
        let mag = hypot(v1.dx, v1.dy) * hypot(v2.dx, v2.dy)
        guard mag > 0 else { return 0 }
        let cosine = max(-1, min(1, (v1.dx * v2.dx + v1.dy * v2.dy) / mag))
        return Double(acos(cosine)) * 180 / .pi
    }

    func update(joints: [PoseJoint: Joint], aspect: CGFloat) -> SquatState {
        // Use the side the camera sees best (side view)
        func sideScore(_ names: [PoseJoint]) -> Float {
            names.reduce(0) { $0 + (joints[$1]?.confidence ?? 0) }
        }
        let left: [PoseJoint] = [.leftShoulder, .leftHip, .leftKnee, .leftAnkle]
        let right: [PoseJoint] = [.rightShoulder, .rightHip, .rightKnee, .rightAnkle]
        let side = sideScore(left) >= sideScore(right) ? left : right

        guard let hipJ = joints[side[1]], let kneeJ = joints[side[2]], let ankleJ = joints[side[3]],
              hipJ.confidence >= minConfidence, kneeJ.confidence >= minConfidence,
              ankleJ.confidence >= minConfidence else {
            state.kneeAngle = nil
            state.hipAngle = nil
            state.message = "Cannot see legs reliably"
            return state
        }
        state.message = nil

        let rawKnee = angle(hipJ.point, kneeJ.point, ankleJ.point, aspect: aspect)
        let knee = smoothed.map { $0 + alpha * (rawKnee - $0) } ?? rawKnee
        smoothed = knee
        state.kneeAngle = knee

        if let shoulderJ = joints[side[0]], shoulderJ.confidence >= minConfidence {
            state.hipAngle = angle(shoulderJ.point, hipJ.point, kneeJ.point, aspect: aspect)
        } else {
            state.hipAngle = nil
        }

        switch state.phase {
        case .standing:
            if knee < startAngle { state.phase = .descending; lowest = knee }
        case .descending:
            lowest = min(lowest, knee)
            if knee <= depthAngle { state.phase = .bottom }
            else if knee > lowest + hysteresis { state.phase = .ascending }
        case .bottom:
            lowest = min(lowest, knee)
            if knee > lowest + hysteresis { state.phase = .ascending }
        case .ascending:
            if knee >= standingAngle {
                if lowest <= depthAngle {
                    state.reps += 1
                    flash = ("Good rep", Date().addingTimeInterval(2))
                } else {
                    flash = ("Not deep enough, rep not counted", Date().addingTimeInterval(2))
                }
                state.phase = .standing
            } else if knee < lowest - hysteresis {
                state.phase = .descending
                lowest = knee
            }
        }

        if let f = flash, Date() < f.until { state.message = f.text }
        return state
    }
}
