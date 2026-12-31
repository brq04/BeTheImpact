import Foundation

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
        case .quads: String(localized: "أمام الفخذ")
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
}
