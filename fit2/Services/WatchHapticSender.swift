import Foundation

/// التواصل مع الساعة (يسهّل الاختبار بدون ساعة فعلية)
@MainActor
protocol WatchHapticSending {
    /// هل الجوال مقترن بساعة؟
    var isWatchPaired: Bool { get }

    /// يرسل النمط للساعة لو كانت متاحة الآن، ويرجع true لو تم الإرسال
    func send(_ pattern: HapticPattern) -> Bool
}

#if canImport(WatchConnectivity)
import WatchConnectivity

/// يتصل بتطبيق الساعة عبر WatchConnectivity ويرسل له أوامر الاهتزاز
final class WatchHapticSender: NSObject, WatchHapticSending, WCSessionDelegate {
    static let shared = WatchHapticSender()

    private override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    var isWatchPaired: Bool {
        WCSession.isSupported() && WCSession.default.isPaired
    }

    func send(_ pattern: HapticPattern) -> Bool {
        guard WCSession.isSupported() else { return false }
        let session = WCSession.default
        #if DEBUG
        // لتشخيص سبب عدم وصول الاهتزاز للساعة (يظهر في Console)
        print("⌚️ activation=\(session.activationState.rawValue) paired=\(session.isPaired) watchAppInstalled=\(session.isWatchAppInstalled) reachable=\(session.isReachable)")
        #endif
        // متاحة فقط لو الاتصال فعّال وتطبيق الساعة مفتوح الآن
        guard session.activationState == .activated, session.isReachable else { return false }
        session.sendMessage(["pattern": pattern.rawValue], replyHandler: nil)
        return true
    }

    // MARK: - WCSessionDelegate (تُستدعى من خيط خلفي)

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        #if DEBUG
        print("⌚️ activation finished: state=\(activationState.rawValue) error=\(String(describing: error))")
        #endif
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    /// بعد تبديل الساعة المقترنة، نعيد التفعيل
    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
}
#else
/// المنصات اللي ما فيها WatchConnectivity (مثل Mac): ما في ساعة، فيهتز الجهاز نفسه
final class WatchHapticSender: WatchHapticSending {
    static let shared = WatchHapticSender()

    private init() {}

    var isWatchPaired: Bool { false }

    func send(_ pattern: HapticPattern) -> Bool { false }
}
#endif
