import Foundation

/// One step of "how to use it".
struct MachineStep: Equatable {
    let title: String
    let detail: String
}

/// A gym machine the model can recognise, and everything we tell the user about it.
struct Machine: Equatable, Identifiable {
    /// The class name the Roboflow model returns, lowercase (for example "leg press").
    let key: String
    let name: String
    let summary: String
    let muscles: String
    let seat: String
    let weight: String
    let firstTime: String
    let steps: [MachineStep]

    var id: String { key }

    /// Name and one-line summary: what we say the moment the machine is recognised.
    var introText: String { "\(name). \(summary)" }

    /// The full explanation, read when the user asks to hear it.
    var spokenGuide: String {
        let spokenSteps = zip(["أولا", "ثانيا", "ثالثا"], steps)
            .map { "\($0). \($1.title). \($1.detail)" }
            .joined(separator: " ")
        return "\(name). \(summary) يشغل \(muscles). المقعد: \(seat). الوزن: \(weight). أول مرة: \(firstTime). \(spokenSteps)"
    }

    /// Recorded intro file, without extension: "machine_leg_press".
    var introVoiceFile: String {
        "machine_" + key.replacingOccurrences(of: " ", with: "_")
    }

    /// Optional recording of the full explanation: "machine_leg_press_guide".
    /// When it is not in the app, the guide is read by the system voice instead.
    var guideVoiceFile: String { introVoiceFile + "_guide" }
}
