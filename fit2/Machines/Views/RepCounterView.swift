import SwiftUI
import Combine
import UIKit
import CoreImage
import CoreText
@preconcurrency import CoreML
@preconcurrency import Vision
@preconcurrency import AVFoundation

struct RepCounterView: View {
    let machineName: String
    @Environment(\.dismiss) private var dismiss
    @State private var count = 0

    private let words = ["واحد", "اثنين", "ثلاثة", "أربعة", "خمسة", "ستة", "سبعة", "ثمانية", "تسعة", "عشرة"]
    private let secondsPerRep = 4.0            // العد بالوقت، ما يحس بحركتك

    init(machineName: String) {
        self.machineName = machineName
    }

    var body: some View {
        VStack(spacing: 16) {
            Text(machineName).font(.appHeading).padding(.top, 12)
            Spacer()
            Text("\(count)")
                .font(.custom("IBMPlexSansArabic-Bold", size: 150, relativeTo: .largeTitle))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .foregroundStyle(Color.accentOrange)
                .accessibilityLabel("العدة \(count) من 10")
            Text("عدة كل 4 ثواني")
                .font(.appBody)
                .foregroundStyle(Color.softText)
            Spacer()
            GymPrimaryButton(title: count == words.count ? "تم" : "إيقاف",
                          icon: count == words.count ? "checkmark" : "stop.fill") { dismiss() }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.ink.ignoresSafeArea())
        .task {
            Speaker.shared.speak("خذ وضعك. نبدأ بعد شوي. وقف إذا حسيت بألم.")
            do {
                try await Task.sleep(for: .seconds(8))
                for index in words.indices {
                    count = index + 1
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    Speaker.shared.speak(words[index])
                    try await Task.sleep(for: .seconds(secondsPerRep))
                }
                Speaker.shared.speak("خلصت عشر عدات. ممتاز.")
            } catch {}
        }
        .accessibilityAction(.magicTap) { dismiss() }
        .accessibilityAction(.escape) { dismiss() }
        .onDisappear { Speaker.shared.stop() }
    }
}
