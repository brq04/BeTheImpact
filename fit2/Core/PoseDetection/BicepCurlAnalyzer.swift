//
//  BicepCurlAnalyzer.swift
//  PoseLab
//
//  Created by malhajri on 17/12/2026.
//
import Foundation
import Vision



enum CurlPhase: String { case extended, curling, top, lowering }

struct CurlState {
    var phase: CurlPhase = .extended
    var reps = 0
    var elbowAngle: Double? = nil
    var upperArmAngle: Double? = nil   // hip-shoulder-elbow, measurement only
    var torsoLean: Double? = nil       // torso vs vertical, measurement only
    var side = "-"
    var message: String? = nil
}

final class BicepCurlAnalyzer {
    // Provisional thresholds in degrees; tune by live testing
    private let extendedAngle = 150.0   // arm counts as extended above this
    private let startAngle = 140.0      // leaving extension starts a curl
    private let topAngle = 70.0         // elbow angle needed to count a rep
    private let hysteresis = 15.0
    private let minConfidence: Float = 0.3
    private let alpha = 0.3             // smoothing factor
    private let sideSwitchMargin: Float = 0.3

    private var smoothedElbow: Double?
    private var smoothedUpper: Double?
    private var smoothedTorso: Double?
    private var smallest = 180.0
    private var useLeft = true
    private var state = CurlState()
    private var flash: (text: String, until: Date)?

    private func jointAngle(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, aspect: CGFloat) -> Double {
        let v1 = CGVector(dx: (a.x - b.x) * aspect, dy: a.y - b.y)
        let v2 = CGVector(dx: (c.x - b.x) * aspect, dy: c.y - b.y)
        let mag = hypot(v1.dx, v1.dy) * hypot(v2.dx, v2.dy)
        guard mag > 0 else { return 0 }
        let cosine = max(-1, min(1, (v1.dx * v2.dx + v1.dy * v2.dy) / mag))
        return Double(acos(cosine)) * 180 / .pi
    }

    private func smooth(_ old: inout Double?, _ new: Double) -> Double {
        let value = old.map { $0 + alpha * (new - $0) } ?? new
        old = value
        return value
    }

    private func resetTracking() {
        smoothedElbow = nil
        smoothedUpper = nil
        smoothedTorso = nil
        smallest = 180
        state.phase = .extended
    }

    func update(joints: [PoseJoint: Joint], aspect: CGFloat) -> CurlState {
        func score(_ names: [PoseJoint]) -> Float {
            names.reduce(0) { $0 + (joints[$1]?.confidence ?? 0) }
        }
        let left: [PoseJoint] = [.leftShoulder, .leftElbow, .leftWrist, .leftHip]
        let right: [PoseJoint] = [.rightShoulder, .rightElbow, .rightWrist, .rightHip]
        let ls = score(left), rs = score(right)

        // Keep the current arm unless the other one is clearly better (avoids flicker)
        let wantLeft = useLeft ? !(rs > ls + sideSwitchMargin) : (ls > rs + sideSwitchMargin)
        if wantLeft != useLeft {
            useLeft = wantLeft
            resetTracking()
        }
        let side = useLeft ? left : right
        state.side = useLeft ? "Left arm" : "Right arm"

        guard let shoulder = joints[side[0]], let elbow = joints[side[1]], let wrist = joints[side[2]],
              shoulder.confidence >= minConfidence, elbow.confidence >= minConfidence,
              wrist.confidence >= minConfidence else {
            state.elbowAngle = nil
            state.upperArmAngle = nil
            state.torsoLean = nil
            state.message = "Cannot see your arm reliably"
            return state
        }
        state.message = nil

        let elbowAngle = smooth(&smoothedElbow,
                                jointAngle(shoulder.point, elbow.point, wrist.point, aspect: aspect))
        state.elbowAngle = elbowAngle

        // Measurements only (no thresholds, no judgement yet)
        if let hip = joints[side[3]], hip.confidence >= minConfidence {
            state.upperArmAngle = smooth(&smoothedUpper,
                                         jointAngle(hip.point, shoulder.point, elbow.point, aspect: aspect))
            let dx = (shoulder.point.x - hip.point.x) * aspect
            let dy = shoulder.point.y - hip.point.y
            state.torsoLean = smooth(&smoothedTorso, abs(atan2(dx, dy)) * 180 / .pi)
        } else {
            state.upperArmAngle = nil
            state.torsoLean = nil
        }

        switch state.phase {
        case .extended:
            if elbowAngle < startAngle { state.phase = .curling; smallest = elbowAngle }
        case .curling:
            smallest = min(smallest, elbowAngle)
            if elbowAngle <= topAngle { state.phase = .top }
            else if elbowAngle > smallest + hysteresis { state.phase = .lowering }
        case .top:
            smallest = min(smallest, elbowAngle)
            if elbowAngle > smallest + hysteresis { state.phase = .lowering }
        case .lowering:
            if elbowAngle >= extendedAngle {
                if smallest <= topAngle {
                    state.reps += 1
                    flash = ("Good rep", Date().addingTimeInterval(2))
                } else {
                    flash = ("Curl not complete, rep not counted", Date().addingTimeInterval(2))
                }
                state.phase = .extended
            } else if elbowAngle < smallest - hysteresis {
                state.phase = .curling
                smallest = elbowAngle
            }
        }

        if let f = flash, Date() < f.until { state.message = f.text }
        return state
    }
}
