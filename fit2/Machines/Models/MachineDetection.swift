import Foundation

/// One box the model drew around something it recognised.
nonisolated struct MachinePrediction: Decodable, Equatable {
    let x: Double
    let width: Double
    let height: Double
    let confidence: Double
    let name: String

    enum CodingKeys: String, CodingKey {
        case x, width, height, confidence
        case name = "class"
    }
}

nonisolated struct MachineInference: Decodable, Equatable {
    let predictions: [MachinePrediction]
}

/// One camera frame, already compressed and ready to send.
nonisolated struct MachineFrame: Sendable {
    let jpeg: Data
    let width: Double
    let height: Double
}

nonisolated enum MachineDetectionError: Error, Equatable {
    /// The key was refused (401 or 403).
    case unauthorized
    /// Any other answer than 200.
    case server(Int)
}
