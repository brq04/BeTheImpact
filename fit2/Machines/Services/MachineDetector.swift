import Foundation

/// Sends one frame to the recognition model and returns what it found.
protocol MachineDetecting {
    func detect(jpeg: Data, apiKey: String) async throws -> MachineInference
}

/// The pictures go to Roboflow's servers.
/// Model: Bangkit Academy, gym equipment object detection (CC BY 4.0).
struct RoboflowMachineDetector: MachineDetecting {
    private let modelID = "gym-equipment-object-detection/1"

    func detect(jpeg: Data, apiKey: String) async throws -> MachineInference {
        guard let url = URL(string: "https://serverless.roboflow.com/\(modelID)") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url, timeoutInterval: 10)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = jpeg.base64EncodedData()

        let (data, response) = try await URLSession.shared.data(for: request)
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard code == 200 else {
            if code == 401 || code == 403 { throw MachineDetectionError.unauthorized }
            throw MachineDetectionError.server(code)
        }
        return try JSONDecoder().decode(MachineInference.self, from: data)
    }
}
