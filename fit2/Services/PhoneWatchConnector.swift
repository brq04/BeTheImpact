//
//  PhoneWatchConnector.swift  (iOS — تطبيق الجوال)
//  يرسل حالة الجلسة والتنبيهات للساعة، ويستقبل منها أوامر الأزرار والنبض
//

import Foundation
import WatchConnectivity

final class PhoneWatchConnector: NSObject, WCSessionDelegate {

    static let shared = PhoneWatchConnector()

    var onReachabilityChange: ((Bool) -> Void)?
    var onHeartRate: ((Double) -> Void)?
    var onCommand: ((WatchCommand) -> Void)?

    override init() {
        super.init()
    }

    func activate() {
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    /// يرسل حالة الجلسة كاملة، ومعها (اختياري) تنبيه يشغّل اهتزاز في الساعة
    func send(_ snapshot: SessionSnapshot, cue: HapticCue? = nil) {
        let s = WCSession.default
        var stamped = snapshot
        stamped.sentAt = Date()
        guard s.activationState == .activated, let data = stamped.encoded() else { return }

        // آخر حالة دايماً محفوظة، عشان لو فتحت الساعة التطبيق بعدين تلقاها
        try? s.updateApplicationContext([WatchMessageKey.snapshot: data])

        // الرسالة المباشرة (فورية) — توصل بس لو تطبيق الساعة شغّال
        guard s.isReachable else { return }
        var message: [String: Any] = [WatchMessageKey.snapshot: data]
        if let cue { message[WatchMessageKey.cue] = cue.rawValue }
        s.sendMessage(message, replyHandler: nil) { error in
            print("Watch send error: \(error.localizedDescription)")
        }
    }

    // MARK: WCSessionDelegate (تنادى من طابور خلفي، فننقل للـ main)

    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        let reachable = session.isReachable
        Task { @MainActor in self.onReachabilityChange?(reachable) }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        Task { @MainActor in self.onReachabilityChange?(reachable) }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        let hr = message[WatchMessageKey.heartRate] as? Double
        let commandRaw = message[WatchMessageKey.command] as? String
        Task { @MainActor in
            if let hr { self.onHeartRate?(hr) }
            if let commandRaw, let command = WatchCommand(rawValue: commandRaw) {
                self.onCommand?(command)
            }
        }
    }
}
