import CoreGraphics
import Foundation

/// The three pictures of the body in Assets.
enum BodySide: String, CaseIterable, Identifiable {
    case front
    case back
    case side

    var id: String { rawValue }

    var title: String {
        switch self {
        case .front: String(localized: "أمام")
        case .back: String(localized: "خلف")
        case .side: String(localized: "جانب")
        }
    }

    var imageName: String {
        switch self {
        case .front: "BodyFront"
        case .back: "BodyBack"
        case .side: "BodySide"
        }
    }

    /// In pixels. The muscle spots below use the same numbers.
    var imageSize: CGSize {
        switch self {
        case .front: CGSize(width: 385, height: 960)
        case .back: CGSize(width: 373, height: 960)
        case .side: CGSize(width: 339, height: 960)
        }
    }
}

enum Muscle: String {
    case quads
    case hamstrings
    case glutes
    case abs
    case lowerBack
    case upperBack
    case chest
    case shoulders
    case biceps
    case triceps

    var name: String {
        switch self {
        case .quads: String(localized: "الفخذ")
        case .hamstrings: String(localized: "خلف الفخذ")
        case .glutes: String(localized: "الأرداف")
        case .abs: String(localized: "البطن")
        case .lowerBack: String(localized: "أسفل الظهر")
        case .upperBack: String(localized: "أعلى الظهر")
        case .chest: String(localized: "الصدر")
        case .shoulders: String(localized: "الأكتاف")
        case .biceps: String(localized: "أمام الذراع")
        case .triceps: String(localized: "خلف الذراع")
        }
    }

    /// Where the muscle is on each picture. Empty when it cannot be seen from there.
    func spots(on side: BodySide) -> [CGRect] {
        switch (self, side) {
        case (.quads, .front): [spot(143, 612, 44, 88), spot(250, 612, 44, 88)]
        case (.quads, .side): [spot(128, 612, 42, 88), spot(222, 622, 40, 86)]
        case (.hamstrings, .back): [spot(140, 622, 40, 82), spot(234, 622, 40, 82)]
        case (.glutes, .back): [spot(150, 446, 44, 46), spot(224, 446, 44, 46)]
        case (.abs, .front): [spot(196, 312, 36, 58)]
        case (.abs, .side): [spot(170, 322, 30, 56)]
        case (.lowerBack, .back): [spot(187, 348, 34, 30)]
        case (.upperBack, .back): [spot(145, 265, 34, 58), spot(235, 265, 34, 58)]
        case (.chest, .front): [spot(155, 238, 46, 30), spot(238, 238, 46, 30)]
        case (.chest, .side): [spot(178, 236, 40, 30)]
        case (.shoulders, .front): [spot(86, 205, 26, 38), spot(303, 205, 26, 38)]
        case (.shoulders, .back): [spot(75, 205, 26, 36), spot(303, 205, 26, 36)]
        case (.shoulders, .side): [spot(272, 205, 34, 42)]
        case (.biceps, .front): [spot(78, 286, 20, 42), spot(312, 286, 20, 42)]
        case (.biceps, .side): [spot(280, 290, 24, 44)]
        case (.triceps, .back): [spot(70, 292, 18, 42), spot(302, 292, 18, 42)]
        default: []
        }
    }

    private func spot(_ centerX: CGFloat, _ centerY: CGFloat, _ halfWidth: CGFloat, _ halfHeight: CGFloat) -> CGRect {
        CGRect(x: centerX - halfWidth, y: centerY - halfHeight, width: halfWidth * 2, height: halfHeight * 2)
    }
}
