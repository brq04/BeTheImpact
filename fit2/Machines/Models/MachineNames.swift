// الأسماء المكتوبة على لوحات الأجهزة.
import SwiftUI
import Combine
import UIKit
import CoreImage
import CoreText
@preconcurrency import CoreML
@preconcurrency import Vision
@preconcurrency import AVFoundation

nonisolated enum MachineNames {
    static let printed: [String: [String]] = [
        "leg press": ["LEG PRESS"],
        "leg extension": ["LEG EXTENSION"],
        "reg curl machine": ["LEG CURL", "HAMSTRING CURL"],
        "chest press machine": ["CHEST PRESS"],
        "chest fly machine": ["CHEST FLY", "PEC FLY", "PEC DECK", "PECTORAL FLY", "BUTTERFLY"],
        "lat pull down": ["LAT PULL DOWN", "LAT PULLDOWN", "PULLDOWN", "PULL DOWN"],
        "seated cable rows": ["SEATED ROW", "LOW ROW", "CABLE ROW"],
        "shoulder press machine": ["SHOULDER PRESS", "OVERHEAD PRESS"],
        "lateral raises machine": ["LATERAL RAISE"],
        "arm curl machine": ["BICEPS CURL", "BICEP CURL", "ARM CURL", "PREACHER CURL"],
        "seated dip machine": ["SEATED DIP", "TRICEPS PRESS", "TRICEP PRESS"],
        "chinning dipping": ["CHIN DIP", "DIP CHIN"],
        "smith machine": ["SMITH MACHINE"]
    ]

    /// الأجهزة اللي أسماؤها مكتوبة في السطور. الاسم ممكن يكون على سطرين ورا بعض
    static func match(_ lines: [String]) -> Set<String> {
        let clean = lines.map { line in
            line.uppercased().map { $0.isLetter ? String($0) : " " }.joined()
                .split(separator: " ").joined(separator: " ")
        }.filter { !$0.isEmpty }
        let candidates = clean + zip(clean, clean.dropFirst()).map { "\($0) \($1)" }
        var keys = Set<String>()
        for text in candidates {
            // EXTENSIONS و ROWS تنحسب مثل المفرد
            let words = " " + text.split(separator: " ")
                .map { $0.count > 3 && $0.hasSuffix("S") && !$0.hasSuffix("SS") && !$0.hasSuffix("CEPS") ? String($0.dropLast()) : String($0) }
                .joined(separator: " ") + " "
            for (key, names) in printed where names.contains(where: { words.contains(" \($0) ") }) {
                keys.insert(key)
            }
        }
        return keys
    }
}
