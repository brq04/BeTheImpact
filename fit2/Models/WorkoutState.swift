import Foundation

/// Where the workout screen is right now.
enum WorkoutState: CaseIterable {
    case learning       // how to do the exercise
    case positioning    // the camera guides the user to the right place
    case cameraDenied   // the app may not use the camera
    case counting
    case counted
    case wrong
    case unsure
    case lostFrame
    case paused
    case resting
    case skipped
    case summary

    /// The user is doing reps.
    var isInSet: Bool {
        switch self {
        case .counting, .counted, .wrong, .unsure: true
        default: false
        }
    }

    var needsCamera: Bool { isInSet || self == .positioning || self == .lostFrame }
}

enum FeedbackTone {
    case neutral
    case success
    case error
}

/// Everything the banner and the bottom sheet need for one state.
struct WorkoutFeedback {
    var bannerText: String?     // nil while the counting goes on quietly
    var bannerSymbol = ""
    var tone: FeedbackTone = .neutral
    let hint: String            // the line next to the number
    var canCountManually = false
}
