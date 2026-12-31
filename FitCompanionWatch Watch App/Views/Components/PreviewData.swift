//
//  PreviewData.swift  (watchOS)
//  Sample session data for the screen previews.
//

import Foundation

extension SessionSnapshot {
    static func preview(_ phase: SessionPhase) -> SessionSnapshot {
        var s = SessionSnapshot()
        s.phase = phase
        s.reps = 8
        s.set = 2
        s.goodReps = 87
        s.totalReps = 96
        s.corrections = 2
        s.restEndsAt = Date().addingTimeInterval(42)
        return s
    }
}
