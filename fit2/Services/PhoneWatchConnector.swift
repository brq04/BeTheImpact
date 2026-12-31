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

    /// What the watch shows when no workout is open: today's exercise, not a made-up one.
    var idleSnapshot: () -> SessionSnapshot = { SessionSnapshot() }
    /// A watch button pressed while no workout is open on the phone ("start" starts today's workout).
    var onIdleCommand: ((WatchCommand) -> Void)?

    override init() {
        super.init()
    }

    var isPaired: Bool { WCSession.isSupported() && WCSession.default.isPaired }

    /// The watch app is open now, so a message arrives at once.
    var isReachable: Bool { WCSession.isSupported() && WCSession.default.isReachable }

    func activate() {
        guard WCSession.isSupported() else {
            print("[WC] WatchConnectivity not supported")
            return
        }
        WCSession.default.delegate = self
        WCSession.default.activate()
        print("[WC] activate() called")
    }

    /// يرسل حالة الجلسة كاملة، ومعها (اختياري) تنبيه يشغّل اهتزاز في الساعة
    func send(_ snapshot: SessionSnapshot, cue: HapticCue? = nil) {
        let s = WCSession.default
        var stamped = snapshot
        let now = Date()
        stamped.sentAt = now
        // The cue is part of the snapshot: whichever way it arrives, the watch plays it once.
        stamped.cue = cue
        stamped.cueID = cue == nil ? nil : Int(now.timeIntervalSince1970 * 1000)

        if let cue {
            print("[WC] send cue=\(cue.rawValue) state=\(s.activationState.rawValue) paired=\(s.isPaired) installed=\(s.isWatchAppInstalled) reachable=\(s.isReachable)")
        }
        guard s.activationState == .activated, let data = stamped.encoded() else {
            if cue != nil { print("[WC] NOT SENT: session not activated, or encoding failed") }
            return
        }

        // آخر حالة دايماً محفوظة، عشان لو فتحت الساعة التطبيق بعدين تلقاها
        do {
            try s.updateApplicationContext([WatchMessageKey.snapshot: data])
        } catch {
            print("[WC] context error: \(error.localizedDescription)")
        }

        // الرسالة المباشرة (فورية) — توصل بس لو تطبيق الساعة شغّال
        guard s.isReachable else { return }
        var message: [String: Any] = [WatchMessageKey.snapshot: data]
        // Older watch builds read the cue from this separate key
        if let cue { message[WatchMessageKey.cue] = cue.rawValue }
        s.sendMessage(message, replyHandler: nil) { error in
            print("[WC] message error: \(error.localizedDescription)")
        }
    }

    /// A vibration by itself (the onboarding lesson). It is not saved as the session state, so the watch
    /// never plays it later by mistake. Returns false if the watch app is not open now.
    @discardableResult
    func sendCueOnly(_ cue: HapticCue) -> Bool {
        let s = WCSession.default
        guard WCSession.isSupported(), s.activationState == .activated, s.isReachable else { return false }
        var snapshot = SessionSnapshot(phase: .lesson)
        let now = Date()
        snapshot.sentAt = now
        snapshot.cue = cue
        snapshot.cueID = Int(now.timeIntervalSince1970 * 1000)
        guard let data = snapshot.encoded() else { return false }
        s.sendMessage([WatchMessageKey.snapshot: data, WatchMessageKey.cue: cue.rawValue], replyHandler: nil) { error in
            print("[WC] message error: \(error.localizedDescription)")
        }
        return true
    }

    // MARK: WCSessionDelegate (تنادى من طابور خلفي، فننقل للـ main)

    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        let reachable = session.isReachable
        print("[WC] activated: state=\(activationState.rawValue) paired=\(session.isPaired) installed=\(session.isWatchAppInstalled) reachable=\(reachable) error=\(String(describing: error))")
        Task { @MainActor in self.onReachabilityChange?(reachable) }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        print("[WC] reachability changed: reachable=\(reachable)")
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
                if let handler = self.onCommand ?? self.onIdleCommand { handler(command) }
            }
        }
    }
}
