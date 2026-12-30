import Foundation
import Vision

enum Exercise: String, CaseIterable, Identifiable {
    case squat = "Squat"
    case curl = "Bicep curl"
    case shoulderPress = "Shoulder press"
    case pushUp = "Push-up"
    case lunge = "Lunge"
    case row = "Dumbbell row"
    case deadlift = "Deadlift"
    var id: String { rawValue }
}

enum CameraView: String { case side, front }
enum Role: String { case shoulder, elbow, wrist, hip, knee, ankle }

// dips: signal falls from rest, reaches the target, returns (squat, curl, push-up...)
// rises: signal rises from rest, reaches the target, returns (shoulder press...)
enum RepPattern { case dips, rises }

struct AngleRoles { let a: Role; let b: Role; let c: Role }   // angle at b

enum MeasurementKind {
    case angle(Role, Role, Role)   // angle at the middle role
    case tilt(Role, Role)          // line from first to second role vs vertical
}

struct Measurement {
    let label: String
    let kind: MeasurementKind
    var roles: [Role] {
        switch kind {
        case .angle(let a, let b, let c): return [a, b, c]
        case .tilt(let a, let b): return [a, b]
        }
    }
}

// Everything exercise-specific lives here. Adding an exercise = adding one of these.
/// A body-position rule checked during the rep (not only how far the movement went).
/// A rep that reaches the target with this fault is not counted, and the user hears what to fix.
struct FormRule {
    let measurement: String        // label of one of the definition's measurements
    let limit: Double              // degrees
    let isMaximum: Bool            // true: the value must stay under the limit. false: it must stay above.

    func isBroken(by worst: Double) -> Bool { isMaximum ? worst > limit : worst < limit }
}

struct ExerciseDefinition {
    let id: String
    let name: String
    let nameAr: String
    let view: CameraView              // preferred camera view
    let pattern: RepPattern
    let signal: AngleRoles            // main angle that drives rep counting
    let startAngle: Double            // movement starts when the signal passes this
    let targetAngle: Double           // signal must reach this to count the rep
    let restAngle: Double             // signal back past this = rep finished
    let hysteresis: Double
    let measurements: [Measurement]   // shown only, no judgement
    let incompleteMessage: String
    /// true: a rep that was not complete says what to fix. false: it only says "not counted, repeat it".
    /// The numbers are provisional until the coach confirms them (see the comment above `ExerciseLibrary`).
    let validated: Bool
    var formRule: FormRule? = nil
}

enum EnginePhase: String { case rest, moving, target, returning }

struct EngineState {
    var phase: EnginePhase = .rest
    var reps = 0
    /// Reps that moved but did not reach the target (each one triggers one correction)
    var incompleteReps = 0
    /// Reps that reached the target but broke the form rule (each one triggers one correction)
    var formFaults = 0
    var signal: Double? = nil
    var measurements: [String: Double] = [:]
    var side = "-"
    var message: String? = nil
}

final class ExerciseEngine {
    let definition: ExerciseDefinition
    private var state = EngineState()
    private var smoothed: [String: Double] = [:]
    private var extreme = Double.greatestFiniteMagnitude
    private var useLeft = true
    private var flash: (text: String, until: Date)?

    private let minConfidence: Float = 0.3
    private let alpha = 0.3
    private let sideSwitchMargin: Float = 0.3
    
    // A movement only counts as an incomplete rep if it was a real attempt.
    // Provisional values: tune by live testing.
    private let minAttemptProgress = 0.5          // fraction of the way from start to target
    private let minAttemptDuration: TimeInterval = 0.4
    private var moveStartedAt = Date()
    private var worstForm: Double?               // the worst value of the form rule's measurement in this rep

    init(_ definition: ExerciseDefinition) { self.definition = definition }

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

    private func angle(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, aspect: CGFloat) -> Double {
        let v1 = CGVector(dx: (a.x - b.x) * aspect, dy: a.y - b.y)
        let v2 = CGVector(dx: (c.x - b.x) * aspect, dy: c.y - b.y)
        let mag = hypot(v1.dx, v1.dy) * hypot(v2.dx, v2.dy)
        guard mag > 0 else { return 0 }
        let cosine = max(-1, min(1, (v1.dx * v2.dx + v1.dy * v2.dy) / mag))
        return Double(acos(cosine)) * 180 / .pi
    }

    private func smooth(_ key: String, _ value: Double) -> Double {
        let v = smoothed[key].map { $0 + alpha * (value - $0) } ?? value
        smoothed[key] = v
        return v
    }
    private func isRealAttempt(extreme: Double, start: Double, target: Double) -> Bool {
        let span = start - target
        guard span > 0 else { return true }
        let progress = (start - extreme) / span
        return progress >= minAttemptProgress
            && Date().timeIntervalSince(moveStartedAt) >= minAttemptDuration
    }

    private func resetTracking() {
        worstForm = nil
        smoothed = [:]
        extreme = Double.greatestFiniteMagnitude
        state.phase = .rest
    }

    func update(joints: [PoseJoint: Joint], aspect: CGFloat) -> EngineState {
        let d = definition

        // Pick the body side the camera sees best; keep it unless the other is clearly better
        var roles: Set<Role> = [d.signal.a, d.signal.b, d.signal.c]
        for m in d.measurements { roles.formUnion(m.roles) }
        func score(left: Bool) -> Float {
            roles.reduce(0) { $0 + (joints[jointName($1, left: left)]?.confidence ?? 0) }
        }
        let ls = score(left: true), rs = score(left: false)
        let wantLeft = useLeft ? !(rs > ls + sideSwitchMargin) : (ls > rs + sideSwitchMargin)
        if wantLeft != useLeft { useLeft = wantLeft; resetTracking() }
        state.side = useLeft ? "Left side" : "Right side"

        func reliable(_ role: Role) -> Joint? {
            guard let j = joints[jointName(role, left: useLeft)], j.confidence >= minConfidence else { return nil }
            return j
        }

        // Validate the joints the main signal needs
        guard let pa = reliable(d.signal.a), let pb = reliable(d.signal.b), let pc = reliable(d.signal.c) else {
            state.signal = nil
            state.measurements = [:]
            state.message = "Cannot see the required joints reliably"
            return state
        }
        state.message = nil

        let value = smooth("signal", angle(pa.point, pb.point, pc.point, aspect: aspect))
        state.signal = value

        // Measurements (display only)
        var values: [String: Double] = [:]
        for m in d.measurements {
            switch m.kind {
            case .angle(let a, let b, let c):
                if let ja = reliable(a), let jb = reliable(b), let jc = reliable(c) {
                    values[m.label] = smooth(m.label, angle(ja.point, jb.point, jc.point, aspect: aspect))
                }
            case .tilt(let a, let b):
                if let ja = reliable(a), let jb = reliable(b) {
                    let dx = (jb.point.x - ja.point.x) * aspect
                    let dy = jb.point.y - ja.point.y
                    values[m.label] = smooth(m.label, abs(atan2(dx, dy)) * 180 / .pi)
                }
            }
        }
        state.measurements = values

        // The form rule is judged over the whole rep: the worst moment counts
        if let rule = d.formRule, state.phase != .rest, let current = values[rule.measurement] {
            worstForm = worstForm.map { rule.isMaximum ? max($0, current) : min($0, current) } ?? current
        }

        // Rep state machine. For "rises" exercises we flip the sign so the same logic applies.
        let sign: Double = d.pattern == .dips ? 1 : -1
        let u = value * sign
        let start = d.startAngle * sign
        let target = d.targetAngle * sign
        let rest = d.restAngle * sign

        switch state.phase {
        case .rest:
            if u < start { state.phase = .moving; extreme = u; moveStartedAt = Date() }
        case .moving:
            extreme = min(extreme, u)
            if u <= target { state.phase = .target }
            else if u > extreme + d.hysteresis { state.phase = .returning }
        case .target:
            extreme = min(extreme, u)
            if u > extreme + d.hysteresis { state.phase = .returning }
        case .returning:
            if u >= rest {
                if extreme <= target {
                    if let rule = d.formRule, let worst = worstForm, rule.isBroken(by: worst) {
                        state.formFaults += 1
                        flash = ("Form fault, rep not counted", Date().addingTimeInterval(2))
                    } else {
                        state.reps += 1
                        flash = ("Good rep", Date().addingTimeInterval(2))
                    }
                } else if isRealAttempt(extreme: extreme, start: start, target: target) {
                    state.incompleteReps += 1
                    flash = (d.incompleteMessage, Date().addingTimeInterval(2))
                }
                state.phase = .rest
                worstForm = nil
            } else if u < extreme - d.hysteresis {
                state.phase = .moving
                extreme = u
            }
        }

        if let f = flash, Date() < f.until { state.message = f.text }
        return state
    }
}

// Exercise definitions. All thresholds are provisional until tested live.
// Corrections are on. The depth targets and the body-position limits below are PROVISIONAL starting values:
// they must be checked with a coach and live testing before the app is released widely.
enum ExerciseLibrary {
    static let squat = ExerciseDefinition(
        id: "squat", name: "Squat", nameAr: "سكوات", view: .side, pattern: .dips,
        signal: AngleRoles(a: .hip, b: .knee, c: .ankle),
        startAngle: 150, targetAngle: 100, restAngle: 160, hysteresis: 15,
        measurements: [
            Measurement(label: "Hip", kind: .angle(.shoulder, .hip, .knee)),
            Measurement(label: "Torso lean", kind: .tilt(.hip, .shoulder))
        ],
        incompleteMessage: "Not deep enough, rep not counted",
        validated: true,
        formRule: FormRule(measurement: "Torso lean", limit: 65, isMaximum: true)
    )

    static let curl = ExerciseDefinition(
        id: "bicep_curl", name: "Bicep curl", nameAr: "تمرين البايسبس", view: .side, pattern: .dips,
        signal: AngleRoles(a: .shoulder, b: .elbow, c: .wrist),
        startAngle: 140, targetAngle: 70, restAngle: 150, hysteresis: 15,
        measurements: [
            Measurement(label: "Upper arm vs torso", kind: .angle(.hip, .shoulder, .elbow)),
            Measurement(label: "Torso lean", kind: .tilt(.hip, .shoulder))
        ],
        incompleteMessage: "Curl not complete, rep not counted",
        validated: true,
        formRule: FormRule(measurement: "Torso lean", limit: 25, isMaximum: true)
    )

    // Elbow angle starts small at the shoulders and grows toward lockout
    static let shoulderPress = ExerciseDefinition(
        id: "shoulder_press", name: "Shoulder press", nameAr: "ضغط الأكتاف", view: .front, pattern: .rises,
        signal: AngleRoles(a: .shoulder, b: .elbow, c: .wrist),
        startAngle: 120, targetAngle: 160, restAngle: 110, hysteresis: 15,
        measurements: [],
        incompleteMessage: "Arm not extended, rep not counted",
        validated: true
    )

    static let pushUp = ExerciseDefinition(
        id: "push_up", name: "Push-up", nameAr: "تمرين الضغط", view: .side, pattern: .dips,
        signal: AngleRoles(a: .shoulder, b: .elbow, c: .wrist),
        startAngle: 150, targetAngle: 100, restAngle: 160, hysteresis: 15,
        measurements: [Measurement(label: "Body line", kind: .angle(.shoulder, .hip, .ankle))],
        incompleteMessage: "Not low enough, rep not counted",
        validated: true,
        formRule: FormRule(measurement: "Body line", limit: 150, isMaximum: false)
    )

    // Both knees bend in a lunge, so one leg's knee angle dips on every rep
    static let lunge = ExerciseDefinition(
        id: "lunge", name: "Lunge", nameAr: "لانجز", view: .side, pattern: .dips,
        signal: AngleRoles(a: .hip, b: .knee, c: .ankle),
        startAngle: 150, targetAngle: 110, restAngle: 160, hysteresis: 15,
        measurements: [Measurement(label: "Torso lean", kind: .tilt(.hip, .shoulder))],
        incompleteMessage: "Not deep enough, rep not counted",
        validated: true,
        formRule: FormRule(measurement: "Torso lean", limit: 35, isMaximum: true)
    )

    static let row = ExerciseDefinition(
        id: "dumbbell_row", name: "Dumbbell row", nameAr: "تجديف بالدمبل", view: .side, pattern: .dips,
        signal: AngleRoles(a: .shoulder, b: .elbow, c: .wrist),
        startAngle: 150, targetAngle: 100, restAngle: 160, hysteresis: 15,
        measurements: [Measurement(label: "Torso lean", kind: .tilt(.hip, .shoulder))],
        incompleteMessage: "Pull not complete, rep not counted",
        validated: true
    )

    // Hip angle (shoulder-hip-knee) closes during the hinge and opens at lockout
    static let deadlift = ExerciseDefinition(
        id: "deadlift", name: "Deadlift", nameAr: "ديدلفت", view: .side, pattern: .dips,
        signal: AngleRoles(a: .shoulder, b: .hip, c: .knee),
        startAngle: 150, targetAngle: 120, restAngle: 160, hysteresis: 15,
        measurements: [
            Measurement(label: "Knee", kind: .angle(.hip, .knee, .ankle)),
            Measurement(label: "Torso lean", kind: .tilt(.hip, .shoulder))
        ],
        incompleteMessage: "Hinge not deep enough, rep not counted",
        validated: true
    )

    static func definition(for exercise: Exercise) -> ExerciseDefinition {
        switch exercise {
        case .squat: return squat
        case .curl: return curl
        case .shoulderPress: return shoulderPress
        case .pushUp: return pushUp
        case .lunge: return lunge
        case .row: return row
        case .deadlift: return deadlift
        }
    }
}
