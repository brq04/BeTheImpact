import Foundation

/// أنماط الاهتزاز التي يتعلّمها المستخدم (Model)
enum HapticPattern: String, CaseIterable, Identifiable {
    /// عدّة صحيحة: نقرة واحدة خفيفة
    case correctRep
    /// عدّة خاطئة: نقرتان متتاليتان
    case wrongRep
    /// انتهت المجموعة: اهتزاز طويل
    case setComplete

    var id: Self { self }

    /// النبضات المكوّنة للنمط، تُستخدم للرسم وللتشغيل
    var beats: [HapticBeat] {
        switch self {
        case .correctRep: [.tap]
        case .wrongRep: [.thud, .thud]
        case .setComplete: [.long]
        }
    }
}
