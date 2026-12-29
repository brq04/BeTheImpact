import AVFoundation

/// الأصوات التي تحتاجها الشاشات (تسهّل الاختبار بدون تشغيل صوت فعلي)
@MainActor
protocol SoundPlaying {
    func playWelcome()
    func playTap()
}

/// يولّد أصواتًا قصيرة وناعمة بالكود (بدون ملفات صوت) ويشغّلها.
@MainActor
final class SoundPlayer: SoundPlaying {
    static let shared = SoundPlayer()

    private var players: [AVAudioPlayer] = []

    private init() {
        #if os(iOS)
        // صوت خفيف لا يوقف موسيقى المستخدم ويحترم زر الصامت.
        // الإعداد والتفعيل خارج الخيط الرئيسي لتفادي تحذير Hang Risk.
        Task.detached(priority: .utility) {
            let session = AVAudioSession.sharedInstance()
            try? session.setCategory(.ambient)
            try? session.setActive(true)
        }
        #endif
    }

    /// نغمة دافئة ناعمة تصعد قليلًا، تُشغَّل مع ظهور الشعلة
    func playWelcome() {
        play(frequencies: [392, 523.25], duration: 0.7, volume: 0.25)
    }

    /// نقرة قصيرة عند الضغط على الأزرار
    func playTap() {
        play(frequencies: [660], duration: 0.12, volume: 0.2)
    }

    // MARK: - Synthesis

    private func play(frequencies: [Double], duration: Double, volume: Float) {
        let data = Self.wavData(frequencies: frequencies, duration: duration)
        guard let player = try? AVAudioPlayer(data: data) else { return }
        player.volume = volume
        player.play()
        players.removeAll { !$0.isPlaying }
        players.append(player)
    }

    /// يبني ملف WAV (16-bit mono) من موجات جيبية مع تدرّج دخول وخروج
    private static func wavData(frequencies: [Double], duration: Double) -> Data {
        let sampleRate = 44_100.0
        let count = Int(sampleRate * duration)
        var samples = [Int16](repeating: 0, count: count)

        for i in 0..<count {
            let t = Double(i) / sampleRate
            let progress = t / duration
            // النغمات تتعاقب: كل تردد يأخذ جزءًا من المدة
            let index = min(Int(progress * Double(frequencies.count)), frequencies.count - 1)
            let freq = frequencies[index]
            // غلاف صوتي: دخول سريع وخروج انسيابي
            let envelope = min(1, t / 0.02) * pow(1 - progress, 2)
            let value = sin(2 * .pi * freq * t) * envelope
            samples[i] = Int16(value * Double(Int16.max))
        }

        var data = Data()
        func append<T: FixedWidthInteger>(_ value: T) {
            var v = value.littleEndian
            withUnsafeBytes(of: &v) { data.append(contentsOf: $0) }
        }

        let dataSize = UInt32(count * 2)
        data.append(contentsOf: Array("RIFF".utf8))
        append(36 + dataSize)
        data.append(contentsOf: Array("WAVEfmt ".utf8))
        append(UInt32(16))
        append(UInt16(1))                      // PCM
        append(UInt16(1))                      // mono
        append(UInt32(sampleRate))
        append(UInt32(sampleRate) * 2)         // byte rate
        append(UInt16(2))                      // block align
        append(UInt16(16))                     // bits per sample
        data.append(contentsOf: Array("data".utf8))
        append(dataSize)
        for s in samples { append(s) }
        return data
    }
}
