//
//  Correction.swift  (watchOS)
//  A form correction shown on the full red screen for a few seconds.
//

import Foundation

struct Correction: Equatable {
    let text: String
    let cue: HapticCue
}
