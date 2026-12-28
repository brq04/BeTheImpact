import SwiftUI
import Combine
import UIKit
import CoreImage
import CoreText
@preconcurrency import CoreML
@preconcurrency import Vision
@preconcurrency import AVFoundation

struct MachineView: View {
    let machine: Machine
    let certainty: GymCertainty
    let back: () -> Void
    let openCamera: () -> Void
    @AccessibilityFocusState private var isTitleFocused: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    init(machine: Machine, certainty: GymCertainty, back: @escaping () -> Void, openCamera: @escaping () -> Void) {
        self.machine = machine
        self.certainty = certainty
        self.back = back
        self.openCamera = openCamera
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack(spacing: 10) {
                    CircleButton(icon: "chevron.backward", label: "رجوع", action: back)
                    Spacer()
                    CircleButton(icon: "camera.fill", label: "صوّر جهاز ثاني", action: openCamera)
                }
                MachineImage(name: machine.imageName, height: 270)
                VStack(alignment: .leading, spacing: 8) {
                    Text(machine.name)
                        .font(.appTitle)
                        .accessibilityLabel(result)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($isTitleFocused)
                    if certainty == .shape {
                        Label("عرفته من شكله. للتأكد صوّر لوحة الجهاز.", systemImage: "checkmark.circle")
                            .font(.appStrong)
                            .foregroundStyle(Color.softText)
                    } else if certainty == .guess {
                        Label("مو متأكد. تحسس الجهاز أو اسأل أحد قبل تستخدمه.", systemImage: "exclamationmark.triangle.fill")
                            .font(.appStrong)
                            .foregroundStyle(Color.accentOrange)
                    }
                    Text(machine.summary)
                        .font(.appBody)
                        .foregroundStyle(Color.softText)
                        .lineSpacing(4)
                }
                Button(action: toggleGuide) {
                    Label("اسمع الشرح", systemImage: "speaker.wave.2.fill")
                        .font(.appStrong)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .background(Color.surface, in: RoundedRectangle(cornerRadius: 16))
                }
                .accessibilityHint("اضغط مرة ثانية للإيقاف")
                facts
                steps
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .accessibilityAction(.magicTap, toggleGuide)
        .accessibilityAction(.escape, back)
        .task {
            if UIAccessibility.isVoiceOverRunning {
                // ينقل VoiceOver إلى اسم الجهاز، فيقراه أول شيء
                try? await Task.sleep(for: .milliseconds(600))
                isTitleFocused = true
            } else {
                Speaker.shared.speak("\(result). \(certainty == .guess ? "تحسس الجهاز أو اسأل أحد قبل تستخدمه." : machine.summary)")
            }
        }
    }

    private var result: String {
        switch certainty {
        case .plate: "مكتوب عليه \(machine.name)"
        case .shape: "\(machine.name). إذا تبي تتأكد صوّر لوحة الجهاز"
        case .guess: "أظنه \(machine.name)، مو متأكد"
        }
    }

    private func toggleGuide() {
        if Speaker.shared.isSpeaking {
            Speaker.shared.stop()
        } else {
            Speaker.shared.speak(machine.spokenGuide)
        }
    }

    private var facts: some View {
        VStack(spacing: 0) {
            fact("العضلات", machine.muscles)
            divider
            fact("المقعد", machine.seat)
            divider
            fact("الوزن", machine.weight)
            divider
            fact("أول مرة", machine.firstTime)
        }
    }

    private var divider: some View {
        Rectangle().fill(Color.hairline).frame(height: 1)
    }

    private func fact(_ title: String, _ value: String) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 16))
        return layout {
            Text(title)
                .font(.appBody)
                .foregroundStyle(Color.softText)
                .frame(minWidth: 84, alignment: .leading)
            Text(value)
                .font(.appStrong)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("طريقة الاستخدام")
                .font(.appHeading)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(machine.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text(["١", "٢", "٣"][min(index, 2)])
                        .font(.appHeading)
                        .foregroundStyle(Color.accentOrange)
                        .frame(minWidth: 18)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(step.title).font(.appStrong)
                        Text(step.detail)
                            .font(.appBody)
                            .foregroundStyle(Color.softText)
                            .lineSpacing(4)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}
