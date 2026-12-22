//
//  WatchSessionManager.swift  (watchOS)
//  يستقبل حالة الجلسة والتنبيهات من الجوال ويشغّل الاهتزاز،
//  ويرسل للجوال أوامر الأزرار والنبض.
//

import Foundation
import Combine
import WatchConnectivity

final class WatchSessionManager: NSObject, ObservableObject, WCSessionDelegate {

    static let shared = WatchSessionManager()

    /// آخر حالة وصلت من الجوال
    @Published private(set) var snapshot = SessionSnapshot()
    @Published private(set) var phoneReachable = false
    /// شاشة التصحيح الحمراء (تظهر ثواني وتختفي)
    @Published private(set) var correction: Correction? = nil
    /// شاشة "الجوال بعيد"
    @Published private(set) var phoneFar = false

    /// كم ثانية تبقى شاشة التصحيح
    private let correctionDuration: Duration = .seconds(2.5)
    private var correctionTask: Task<Void, Never>?

    func activate() {
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    // MARK: أوامر للجوال

    /// يرسل أمر زر للجوال. لو الجوال مو متصل يطلع شاشة "الجوال بعيد"
    func send(_ command: WatchCommand) {
        let s = WCSession.default
        guard s.activationState == .activated, s.isReachable else {
            showPhoneFar()
            return
        }
        s.sendMessage([WatchMessageKey.command: command.rawValue], replyHandler: nil) { [weak self] _ in
            Task { @MainActor in self?.showPhoneFar() }
        }
    }

    func sendHeartRate(_ bpm: Double) {
        let s = WCSession.default
        guard s.activationState == .activated, s.isReachable else { return }
        s.sendMessage([WatchMessageKey.heartRate: bpm], replyHandler: nil, errorHandler: nil)
    }

    func dismissPhoneFar() {
        phoneFar = false
    }

    // MARK: استقبال

    private func apply(snapshot newSnapshot: SessionSnapshot?, cue: HapticCue?) {
        // نتجاهل الحالة القديمة اللي توصل متأخرة، عشان العدّ ما يرجع لورا
        if let newSnapshot, !isOlderThanCurrent(newSnapshot) {
            snapshot = newSnapshot
        }
        guard let cue else { return }

        HapticPlayer.play(cue)

        if cue.isError {
            showCorrection(Correction(text: snapshot.correctionText ?? cue.arabicName, cue: cue))
        } else if cue == .good || cue == .setDone || cue == .workoutDone || cue == .restOver {
            // أي تقدّم يلغي شاشة التصحيح
            correctionTask?.cancel()
            correction = nil
        }
    }

    private func isOlderThanCurrent(_ candidate: SessionSnapshot) -> Bool {
        guard let new = candidate.sentAt, let current = snapshot.sentAt else { return false }
        return new < current
    }

    private func showCorrection(_ value: Correction) {
        correction = value
        correctionTask?.cancel()
        correctionTask = Task { [weak self, correctionDuration] in
            try? await Task.sleep(for: correctionDuration)
            guard !Task.isCancelled else { return }
            self?.correction = nil
        }
    }

    private func showPhoneFar() {
        guard !phoneFar else { return }
        phoneFar = true
        HapticPlayer.play(.lost)
    }

    private func reachabilityChanged(_ reachable: Bool) {
        let wasReachable = phoneReachable
        phoneReachable = reachable
        // انقطع الاتصال وسط التمرين → ننبّه
        if wasReachable && !reachable && (snapshot.phase == .counting || snapshot.phase == .rest) {
            showPhoneFar()
        }
        if reachable { phoneFar = false }
    }

    // MARK: WCSessionDelegate (تنادى من طابور خلفي، فننقل للـ main)

    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        let reachable = session.isReachable
        let data = session.receivedApplicationContext[WatchMessageKey.snapshot] as? Data
        Task { @MainActor in
            self.reachabilityChanged(reachable)
            if let data, let snap = SessionSnapshot.decode(data) {
                self.apply(snapshot: snap, cue: nil)
            }
        }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        Task { @MainActor in self.reachabilityChanged(reachable) }
    }

    /// رسالة فورية: الحالة + (اختياري) تنبيه
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        let data = message[WatchMessageKey.snapshot] as? Data
        let cueRaw = message[WatchMessageKey.cue] as? String
        Task { @MainActor in
            let snap = data.flatMap { SessionSnapshot.decode($0) }
            let cue = cueRaw.flatMap { HapticCue(rawValue: $0) }
            self.apply(snapshot: snap, cue: cue)
        }
    }

    /// آخر حالة محفوظة (توصل حتى لو التطبيق كان مسكّر)
    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        let data = applicationContext[WatchMessageKey.snapshot] as? Data
        Task { @MainActor in
            if let data, let snap = SessionSnapshot.decode(data) {
                self.apply(snapshot: snap, cue: nil)
            }
        }
    }
}
