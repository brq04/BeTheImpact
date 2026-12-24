//
//  HapticPlayer.swift  (watchOS)
//  كل إشارة لها نمط مختلف تحسه المستخدمة بدون ما تشوف الشاشة.
//  الأنماط مصممة تكون مختلفة بالعدد والإيقاع، عشان تنفهم باللمس بس.
//

import WatchKit

enum HapticPlayer {
    /// Increases with every new cue. Pending pulses from an older pattern see a
    /// different value and are skipped, so two patterns never blend together.
    private static var generation = 0

    static func play(_ cue: HapticCue) {
        generation += 1
        let device = WKInterfaceDevice.current()
        switch cue {
        case .start:
            device.play(.start)                                  // نبضة بداية
        case .good:
            device.play(.start)                                  // نبضة وحدة قوية لكل عدّة صحيحة
        case .wrongForm:
            device.play(.retry)                                  // نبضتين قويتين
            after(0.4) { device.play(.retry) }
        case .fixUp:
            device.play(.directionUp)                            // نبضتين صاعدة
            after(0.35) { device.play(.directionUp) }
        case .goLower:
            device.play(.directionDown)                          // نبضتين نازلة
            after(0.35) { device.play(.directionDown) }
        case .notCounted:
            device.play(.retry)                                  // نبضتين: الحركة غلط وما انحسبت
            after(0.4) { device.play(.retry) }
        case .lost:
            device.play(.failure)                                // نبضة فشل
        case .found:
            device.play(.success)
        case .setDone:
            device.play(.notification)                           // ثلاث نبضات
            after(0.5) { device.play(.notification) }
            after(1.0) { device.play(.success) }
        case .restEnding:
            device.play(.click)                                  // نقرتين خفيفة = استعدّي
            after(0.3) { device.play(.click) }
        case .restOver:
            device.play(.start)                                  // بداية قوية مضاعفة = يلا
            after(0.4) { device.play(.start) }
        case .workoutDone:
            device.play(.success)                                // احتفال طويل
            after(0.4) { device.play(.success) }
            after(0.8) { device.play(.notification) }
            after(1.3) { device.play(.success) }
        }
    }

    /// Plays the rest of a pattern later, unless a newer cue has started meanwhile.
    private static func after(_ seconds: Double, _ block: @escaping () -> Void) {
        let scheduledGeneration = generation
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
            guard generation == scheduledGeneration else { return }
            block()
        }
    }
}
