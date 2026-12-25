import Observation
import WatchConnectivity
import WatchKit

/// يستقبل أوامر الاهتزاز من الجوال ويشغّلها على الساعة.
/// نسخة وحدة تعيش طول عمر التطبيق، لأن WCSession يحتفظ بالـ delegate بشكل ضعيف.
@Observable
final class WatchHapticReceiver: NSObject, WCSessionDelegate {
    static let shared = WatchHapticReceiver()

    /// آخر نمط وصل من الجوال (يظهر على شاشة الساعة للتأكد من الوصول)
    private(set) var lastPattern: String?

    private override init() {
        super.init()
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {}

    /// تصل من الجوال على خيط خلفي، فننتقل للخيط الرئيسي قبل تشغيل الاهتزاز
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let key = message["pattern"] as? String else { return }
        Task { @MainActor in
            await self.play(patternKey: key)
        }
    }

    /// يحوّل اسم النمط إلى اهتزاز الساعة الجاهز من أبل.
    /// شدّة ومدة اهتزازات الساعة ثابتة ولا تتغيّر، فنقوّيها باختيار نوع أقوى أو بتكرارها.
    private func play(patternKey: String) async {
        lastPattern = patternKey
        let device = WKInterfaceDevice.current()

        switch patternKey {
        case "correctRep":
            // عدّة صحيحة: نقرة واحدة أقوى من .click الخفيفة
            device.play(.start)
        case "wrongRep":
            // عدّة خاطئة: حاول مرة ثانية
            device.play(.retry)
        case "setComplete":
            // انتهت المجموعة: ثلاث نجاحات متتالية فتصير أطول (حوالي ثانية ونصف)
            for round in 0..<3 {
                device.play(.success)
                if round < 2 { try? await Task.sleep(for: .milliseconds(500)) }
            }
        default:
            break
        }

        // نشيل الإضاءة من الحالة بعد ثانيتين
        try? await Task.sleep(for: .seconds(2))
        if lastPattern == patternKey { lastPattern = nil }
    }
}
