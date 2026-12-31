//
//  LessonScreen.swift  (watchOS)
//  شاشة ٨: درس الاهتزازات. تظهر مع خطوة «ثلاثة اهتزازات فقط» في الجوال
//

import SwiftUI

struct LessonScreen: View {
    /// The vibration that plays now. Its row lights up. `nil` before the user taps "try" on the phone.
    let playing: HapticCue?

    var body: some View {
        VStack(spacing: 4) {
            Text("الاهتزازات")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            Text(playing == nil ? "اضغط «جرّب» في الجوال" : "اشعر بها في معصمك")
                .font(.caption2)
                .foregroundStyle(playing == nil ? Color.secondary : WatchTheme.orange)

            row(.good, title: Text("lesson.correctRep"), spoken: Text("نقرة واحدة خفيفة"))
            row(.wrongForm, title: Text("عدّة خاطئة"), spoken: Text("نقرتان متتاليتان"))
            row(.setDone, title: Text("انتهت المجموعة"), spoken: Text("اهتزاز طويل"))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .animation(.easeOut(duration: 0.15), value: playing)
    }

    private func row(_ cue: HapticCue, title: Text, spoken: Text) -> some View {
        let isPlaying = playing == cue
        return HStack(spacing: 6) {
            title
                .font(.footnote.bold())
            Spacer(minLength: 4)
            HapticBeats(cue: cue, isPlaying: isPlaying)
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, minHeight: 32, maxHeight: 48)
        .background(isPlaying ? WatchTheme.orange.opacity(0.18) : WatchTheme.card, in: shape)
        .overlay { if isPlaying { shape.strokeBorder(WatchTheme.orange, lineWidth: 2) } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(spoken)
        .accessibilityAddTraits(isPlaying ? .isSelected : [])
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 16) }
}

/// The shape of a vibration: a dot for each tap, a capsule for the long one. Waves show that it plays now.
private struct HapticBeats: View {
    let cue: HapticCue
    let isPlaying: Bool

    var body: some View {
        HStack(spacing: 3) {
            if isPlaying { wave("wave.3.left") }
            switch cue {
            case .wrongForm:
                dot
                dot
            case .setDone:
                Capsule().frame(width: 22, height: 10)
            default:
                dot
            }
            if isPlaying { wave("wave.3.right") }
        }
        .foregroundStyle(isPlaying ? WatchTheme.orange : Color.secondary)
        .environment(\.layoutDirection, .leftToRight)      // the waves always open outwards
    }

    private var dot: some View { Circle().frame(width: 10, height: 10) }

    private func wave(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 10, weight: .bold))
    }
}

#Preview("قبل الضغط") {
    LessonScreen(playing: nil)
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("وقت الاهتزاز") {
    LessonScreen(playing: .wrongForm)
        .environment(\.layoutDirection, .rightToLeft)
}
