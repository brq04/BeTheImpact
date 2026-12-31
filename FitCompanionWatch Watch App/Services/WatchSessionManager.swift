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
    /// الاهتزاز اللي يشتغل الحين في درس الاهتزازات
    @Published private(set) var lessonCue: HapticCue? = nil

    /// كم ثانية تبقى شاشة التصحيح
    private let correctionDuration: Duration = .seconds(2.5)
    private var correctionTask: Task<Void, Never>?
    /// كم ثانية يبقى الصف مضيء في درس الاهتزازات
    private let lessonCueDuration: Duration = .seconds(1.6)
    private var lessonTask: Task<Void, Never>?
    /// Ids of the cues already played (the last 20)
    private var playedCueIDs: [Int] = []
    /// A cue older than this (seconds) is no longer meaningful, e.g. the app was just reopened
    private let maxCueAge: TimeInterval = 3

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

    private func apply(snapshot newSnapshot: SessionSnapshot?) {
        guard let newSnapshot else { return }
        // نتجاهل الحالة القديمة اللي توصل متأخرة، عشان العدّ ما يرجع لورا
        if !isOlderThanCurrent(newSnapshot) {
            snapshot = newSnapshot
        }
        playCueIfNew(from: newSnapshot)
    }

    /// The same snapshot can arrive twice (direct message and application context).
    /// Each cue id is played once, and a cue that arrives too late is skipped.
    private func playCueIfNew(from received: SessionSnapshot) {
        guard let cue = received.cue, let id = received.cueID, !playedCueIDs.contains(id) else { return }
        playedCueIDs.append(id)
        if playedCueIDs.count > 20 { playedCueIDs.removeFirst() }

        let age = Date().timeIntervalSince(received.sentAt ?? Date())
        print("Haptic cue \(cue.rawValue): arrived after \(Int(age * 1000)) ms")
        guard age < maxCueAge else { return }

        HapticPlayer.play(cue)

        if received.phase == .lesson {
            showLessonCue(cue)      // في الدرس يضيء صفه بس، بدون شاشة التصحيح الحمراء
        } else if cue.isError {
            showCorrection(Correction(text: received.correctionText ?? cue.arabicName, cue: cue))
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

    private func showLessonCue(_ cue: HapticCue) {
        lessonCue = cue
        lessonTask?.cancel()
        lessonTask = Task { [weak self, lessonCueDuration] in
            try? await Task.sleep(for: lessonCueDuration)
            guard !Task.isCancelled else { return }
            self?.lessonCue = nil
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
                self.apply(snapshot: snap)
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
        Task { @MainActor in
            let snap = data.flatMap { SessionSnapshot.decode($0) }
            self.apply(snapshot: snap)
        }
    }

    /// آخر حالة محفوظة (توصل حتى لو التطبيق كان مسكّر)
    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        let data = applicationContext[WatchMessageKey.snapshot] as? Data
        Task { @MainActor in
            if let data, let snap = SessionSnapshot.decode(data) {
                self.apply(snapshot: snap)
            }
        }
    }
}
