import Foundation
import Vision

enum SetupIssue: Equatable, CaseIterable {
    case noBody, partlyVisible, tooClose, tooFar
    case moveRight, moveLeft                      // in the user's own left/right
    case turnToSide, turnMoreClockwise, turnBackCounterClockwise, faceCamera
}

struct SetupStatus {
    var issue: SetupIssue? = nil     // nil = setup is correct
    var alignedNow = false           // true on the frame the body orientation first becomes correct
    var size: Double? = nil          // body extent as a fraction of the frame
    var centerX: Double? = nil       // 0 = left edge, 1 = right edge of the screen
    var shoulderRatio: Double? = nil // shoulder span / torso length
    var detail = ""                  // diagnostic text shown on screen
}

final class SetupGuide {
    // All values below are provisional: calibrate them with the numbers shown on screen
    private let minConfidence: Float = 0.3
    private let seenConfidence: Float = 0.1   // anything above this tells us where the body is
    private let edgeMargin: CGFloat = 0.03
    private let centerTolerance = 0.15
    private let sideRatioMax = 0.35      // side-on if ratio is at or below this
    private let sideRatioLeave = 0.43    // ...and stays side-on until it passes this
    private let frontRatioMin = 0.6      // facing the camera if ratio is at or above this
    private let frontRatioLeave = 0.5
    private let cutOffSize = 0.35        // lower body missing and body this big = too close

    private var orientationOK = false
    private var lastExercise: Exercise?

    func reset() { orientationOK = false }

    private func jointName(_ role: Role, left: Bool) -> PoseJoint {
        switch role {
        case .shoulder: return left ? .leftShoulder : .rightShoulder
        case .elbow:    return left ? .leftElbow : .rightElbow
        case .wrist:    return left ? .leftWrist : .rightWrist
        case .hip:      return left ? .leftHip : .rightHip
        case .knee:     return left ? .leftKnee : .rightKnee
        case .ankle:    return left ? .leftAnkle : .rightAnkle
        }
    }

    // Joints that must be visible for the exercise (all lists include shoulder and hip)
    private func neededRoles(for exercise: Exercise) -> [Role] {
        switch exercise {
        case .squat, .lunge, .deadlift: return [.shoulder, .hip, .knee, .ankle]
        case .pushUp: return [.shoulder, .elbow, .wrist, .hip, .knee, .ankle]
        case .curl, .shoulderPress: return [.shoulder, .elbow, .wrist, .hip]
        case .row: return [.shoulder, .elbow, .wrist, .hip, .knee]
        }
    }

    // Minimum body size as a fraction of the frame
    private func minSize(for exercise: Exercise) -> Double {
        switch exercise {
        case .pushUp: return 0.50
        case .curl, .shoulderPress: return 0.20
        case .row: return 0.25
        default: return 0.40
        }
    }

    func analyze(joints: [PoseJoint: Joint], aspect: CGFloat, exercise: Exercise, view: CameraView) -> SetupStatus {
        var status = SetupStatus()
        if exercise != lastExercise { lastExercise = exercise; orientationOK = false }

        // Anything Vision found, even with low confidence, tells us roughly where the body is
        let seenAll = joints.values.filter { $0.confidence >= seenConfidence }
        guard !seenAll.isEmpty else {
            status.issue = .noBody
            status.detail = "nothing detected"
            return status
        }

        let needed = neededRoles(for: exercise)
        func score(left: Bool) -> Float {
            needed.reduce(0) { $0 + (joints[jointName($1, left: left)]?.confidence ?? 0) }
        }
        // Front view needs both sides; side view needs the better-seen side
        let chosenLeft = score(left: true) >= score(left: false)
        let sides: [Bool] = view == .front ? [true, false] : [chosenLeft]

        var focus: [CGPoint] = []     // needed joints found at any confidence (+ head)
        var missing: [Role] = []      // needed joints not confident enough
        for left in sides {
            for role in needed {
                if let j = joints[jointName(role, left: left)] {
                    if j.confidence >= seenConfidence { focus.append(j.point) }
                    if j.confidence < minConfidence { missing.append(role) }
                } else {
                    missing.append(role)
                }
            }
        }
        if let nose = joints[.nose], nose.confidence >= seenConfidence { focus.append(nose.point) }
        if focus.isEmpty { focus = seenAll.map { $0.point } }

        // Which frame edges does the body touch? (y origin is bottom-left)
        var nearLeft = false, nearRight = false, nearTop = false, nearBottom = false
        for p in focus {
            if p.x < edgeMargin { nearLeft = true }
            if p.x > 1 - edgeMargin { nearRight = true }
            if p.y < edgeMargin { nearBottom = true }
            if p.y > 1 - edgeMargin { nearTop = true }
        }
        let verticalCut = nearTop || nearBottom || (nearLeft && nearRight)

        let xs = focus.map { Double($0.x) }
        let ys = focus.map { Double($0.y) }
        let size = max((xs.max() ?? 0) - (xs.min() ?? 0), (ys.max() ?? 0) - (ys.min() ?? 0))
        let centerX = ((xs.min() ?? 0.5) + (xs.max() ?? 0.5)) / 2
        status.size = size
        status.centerX = centerX

        var edges: [String] = []
        if nearLeft { edges.append("left") }
        if nearRight { edges.append("right") }
        if nearTop { edges.append("top") }
        if nearBottom { edges.append("bottom") }
        status.detail = "missing: \(missing.isEmpty ? "-" : missing.map { $0.rawValue }.joined(separator: ",")) | edge: \(edges.isEmpty ? "-" : edges.joined(separator: ","))"

        // Left/right instruction, always in the user's own left/right.
        // Assumes the screen is mirrored (screen-left = the user's left).
        func offCenter() -> SetupIssue? {
            if nearLeft && !nearRight { return .moveRight }
            if nearRight && !nearLeft { return .moveLeft }
            if centerX < 0.5 - centerTolerance { return .moveRight }
            if centerX > 0.5 + centerTolerance { return .moveLeft }
            return nil
        }

        // Some needed joints are missing: still give a useful instruction
        if !missing.isEmpty {
            if let move = offCenter() { status.issue = move; return status }
            let lowerMissing = missing.contains(.knee) || missing.contains(.ankle)
            if verticalCut || (lowerMissing && size >= cutOffSize) {
                status.issue = .tooClose
            } else if size < minSize(for: exercise) {
                status.issue = .tooFar
            } else {
                status.issue = .partlyVisible
            }
            return status
        }

        // Everything is visible. 1) Distance
        if verticalCut { status.issue = .tooClose; return status }
        if size < minSize(for: exercise) { status.issue = .tooFar; return status }

        // 2) Orientation: shoulder span relative to torso length
        let torsoLeft = view == .front ? true : chosenLeft
        guard let shoulder = joints[jointName(.shoulder, left: torsoLeft)],
              let hip = joints[jointName(.hip, left: torsoLeft)] else {
            status.issue = .partlyVisible
            return status
        }
        func dist(_ a: CGPoint, _ b: CGPoint) -> Double { Double(hypot((a.x - b.x) * aspect, a.y - b.y)) }
        let torso = dist(shoulder.point, hip.point)
        guard torso > 0.01 else { status.issue = .partlyVisible; return status }
        var span = 0.0
        if let ls = joints[.leftShoulder], let rs = joints[.rightShoulder], ls.confidence > 0, rs.confidence > 0 {
            span = dist(ls.point, rs.point)
        }
        let ratio = span / torso
        status.shoulderRatio = ratio

        switch view {
        case .side:
            let ok = orientationOK ? ratio <= sideRatioLeave : ratio <= sideRatioMax
            if ok {
                if !orientationOK { status.alignedNow = true }
                orientationOK = true
            } else {
                let wasOK = orientationOK
                orientationOK = false
                status.issue = wasOK ? .turnBackCounterClockwise
                                     : (ratio >= frontRatioMin ? .turnToSide : .turnMoreClockwise)
                return status
            }
        case .front:
            let ok = orientationOK ? ratio >= frontRatioLeave : ratio >= frontRatioMin
            if ok {
                if !orientationOK { status.alignedNow = true }
                orientationOK = true
            } else {
                orientationOK = false
                status.issue = .faceCamera
                return status
            }
        }

        // 3) Centering
        status.issue = offCenter()
        return status
    }
}
