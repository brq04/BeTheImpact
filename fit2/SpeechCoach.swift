//
//  SpeechCoach.swift  (iOS — تطبيق الجوال)
//  "تصحيح بالصوت": الجوال ينطق العدّ والتصحيحات بالعربي
//

import AVFoundation

final class SpeechCoach {

    private let synthesizer = AVSpeechSynthesizer()
    private let voice = AVSpeechSynthesisVoice(language: "ar-SA")

    init() {
        // يشتغل الصوت حتى لو الجوال على الصامت، ويخفّض صوت الموسيقى وقت الكلام
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.duckOthers, .mixWithOthers])
    }

    /// ينطق النص. لو urgent يقطع أي كلام شغّال (للتصحيحات)
    func say(_ text: String, urgent: Bool = false) {
        if urgent, synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        try? AVAudioSession.sharedInstance().setActive(true)
        synthesizer.speak(utterance)
    }
}
