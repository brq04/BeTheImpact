import Foundation
#if os(iOS)
import CoreHaptics
#endif

/// تشغيل أنماط الاهتزاز (يسهّل الاختبار بدون اهتزاز فعلي)
@MainActor
protocol HapticPlaying {
    func play(_ pattern: HapticPattern)
}

/// يشغّل اهتزازات الجوال بدقة عبر Core Haptics (على iOS فقط، والمحاكي لا يهتز)
final class HapticPlayer: HapticPlaying {
    static let shared = HapticPlayer()

    #if os(iOS)
    private var engine: CHHapticEngine?
    #endif

    /// لو الساعة متصلة وتطبيقها مفتوح، يهتز عندها بدل الجوال
    private let watch: WatchHapticSending = WatchHapticSender.shared

    private init() {}

    func play(_ pattern: HapticPattern) {
        #if os(iOS)
        if watch.send(pattern) { return }

        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }

        do {
            let engine = try CHHapticEngine()
            try engine.start()
            // نحتفظ بالمحرّك حتى ينتهي الاهتزاز
            self.engine = engine

            let hapticPattern = try CHHapticPattern(events: events(for: pattern), parameters: [])
            let player = try engine.makePlayer(with: hapticPattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            // الاهتزاز ميزة مساندة، فلا نوقف التطبيق لو فشل
        }
        #endif
    }

    #if os(iOS)
    /// يحوّل نبضات النمط إلى أحداث Core Haptics متتابعة
    private func events(for pattern: HapticPattern) -> [CHHapticEvent] {
        var events: [CHHapticEvent] = []
        var time: TimeInterval = 0

        for beat in pattern.beats {
            switch beat {
            case .tap:
                // نقرة حادة وقوية: "تك" واضحة
                events.append(event(.hapticTransient, intensity: 1.0, sharpness: 1.0, at: time))
                time += 0.2
            case .thud:
                // نقرة ثقيلة مكتومة، أطول وأعمق، فتختلف بوضوح عن "التك"
                events.append(event(.hapticContinuous, intensity: 1.0, sharpness: 0.1, at: time, duration: 0.15))
                time += 0.35
            case .long:
                // اهتزاز طويل ومستمر
                events.append(event(.hapticContinuous, intensity: 1.0, sharpness: 0.5, at: time, duration: 1.0))
                time += 1.0
            }
        }
        return events
    }

    /// يبني حدث اهتزاز بالشدّة والحدّة المطلوبتين
    private func event(
        _ type: CHHapticEvent.EventType,
        intensity: Float,
        sharpness: Float,
        at time: TimeInterval,
        duration: TimeInterval = 0
    ) -> CHHapticEvent {
        CHHapticEvent(
            eventType: type,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
            ],
            relativeTime: time,
            duration: duration
        )
    }
    #endif
}
