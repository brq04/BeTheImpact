import Foundation
import Observation

/// Keeps the profile in one file on the device.
/// Temporary: replace the file with SwiftData when the team's data branch is merged.
@Observable
final class ProfileStore {
    var profile: UserProfile {
        didSet { save() }
    }

    private let fileURL: URL?

    init(fileURL: URL? = URL.documentsDirectory.appending(path: "profile.json")) {
        self.fileURL = fileURL
        let data = fileURL.flatMap { try? Data(contentsOf: $0) }
        profile = data.flatMap { try? JSONDecoder().decode(UserProfile.self, from: $0) } ?? UserProfile()
    }

    private func save() {
        guard let fileURL, let data = try? JSONEncoder().encode(profile) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}

// Sample data for previews only. Nothing is saved.
extension ProfileStore {
    static func preview(plan: TrainingPlan? = .fullBody) -> ProfileStore {
        let store = ProfileStore(fileURL: nil)
        store.profile = UserProfile(name: "نورة", plan: plan, workoutsDone: 9, minutes: 240,
                                    correctReps: 85, totalReps: 100)
        return store
    }

    /// A user who just opened the app.
    static var emptyPreview: ProfileStore { ProfileStore(fileURL: nil) }
}
