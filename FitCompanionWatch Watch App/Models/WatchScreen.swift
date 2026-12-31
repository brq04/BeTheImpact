//
//  WatchScreen.swift  (watchOS)
//  The watch screens from the design. The ViewModel decides which one is visible.
//

import Foundation

enum WatchScreen: Equatable {
    case ready
    case counting
    case correction(Correction)
    case rest
    case paused
    case done
    case phoneFar
    case lesson(playing: HapticCue?)

    /// Stable identifier used to animate between screens.
    var id: String {
        switch self {
        case .ready: return "ready"
        case .counting: return "counting"
        case .correction: return "correction"
        case .rest: return "rest"
        case .paused: return "paused"
        case .done: return "done"
        case .phoneFar: return "phoneFar"
        case .lesson: return "lesson"
        }
    }
}
