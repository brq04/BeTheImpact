import Foundation

/// التواصل مع الساعة (يسهّل الاختبار بدون ساعة فعلية)
@MainActor
protocol WatchHapticSending {
    /// هل الجوال مقترن بساعة؟
    var isWatchPaired: Bool { get }

    /// هل تطبيقنا مفتوح على الساعة الحين؟ بدونه ما يوصل الاهتزاز
    var isWatchAppOpen: Bool { get }

    /// يرسل النمط للساعة لو كانت متاحة الآن، ويرجع true لو تم الإرسال
    func send(_ pattern: HapticPattern) -> Bool

    /// Opens the lesson on the watch, or takes the watch back to its first screen.
    func showLesson(_ isShown: Bool)
}

/// درس الاهتزاز في الـ onboarding.
/// ما عاد له WCSession خاص فيه: كل الاتصال بالساعة يمر عبر `PhoneWatchConnector` (مسموح delegate واحد بس)،
/// وتطبيق الساعة نفسه واحد (FitCompanionWatch) يفهم نفس الـ HapticCue اللي يستخدمها التمرين.
final class WatchHapticSender: WatchHapticSending {
    static let shared = WatchHapticSender()

    private init() {
        PhoneWatchConnector.shared.activate()
    }

    var isWatchPaired: Bool { PhoneWatchConnector.shared.isPaired }
    var isWatchAppOpen: Bool { PhoneWatchConnector.shared.isReachable }

    func send(_ pattern: HapticPattern) -> Bool {
        #if DEBUG
        print("⌚️ lesson cue=\(pattern.cue.rawValue) paired=\(isWatchPaired) reachable=\(PhoneWatchConnector.shared.isReachable)")
        #endif
        return PhoneWatchConnector.shared.sendCueOnly(pattern.cue)
    }

    func showLesson(_ isShown: Bool) {
        let connector = PhoneWatchConnector.shared
        connector.send(isShown ? SessionSnapshot(phase: .lesson) : connector.idleSnapshot())
    }
}

private extension HapticPattern {
    /// نفس الأنماط الثلاثة اللي تعلّمها الدرس، مقابل تنبيهات التمرين في الساعة
    var cue: HapticCue {
        switch self {
        case .correctRep: .good
        case .wrongRep: .wrongForm
        case .setComplete: .setDone
        }
    }
}
