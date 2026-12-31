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
                    RoundButton(symbol: "chevron.backward", label: "رجوع", action: back)
                    Spacer()
                    RoundButton(symbol: "camera.fill", label: "صوّر جهاز ثاني", action: openCamera)
                }
                MachineImage(name: machine.imageName, height: 270)
                VStack(alignment: .leading, spacing: 8) {
                    Text(machine.name)
                        .font(.title.weight(.heavy))
                        .accessibilityLabel(result)
                        .accessibilityAddTraits(.isHeader)
                    if certainty == .shape {
                        Label("عرفته من شكله. للتأكد صوّر لوحة الجهاز.", systemImage: "checkmark.circle")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.secondary)
                    } else if certainty == .guess {
                        Label("مو متأكد. تحسس الجهاز أو اسأل أحد قبل تستخدمه.", systemImage: "exclamationmark.triangle.fill")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Color.brand)
                    }
                    Text(machine.summary)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .lineSpacing(4)
                }
                AppButton(title: "اسمع الشرح", symbol: "speaker.wave.2.fill", kind: .secondary, action: toggleGuide)
                    .accessibilityHint("اضغط مرة ثانية للإيقاف")
                facts
                steps
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .accessibilityAction(.magicTap, toggleGuide)
        .accessibilityAction(.escape, back)
        .task {
            // The recorded explanation plays as soon as the machine is known.
            // A machine that is only a guess gets a warning instead, and the recording waits for the button.
            if certainty == .guess {
                Speaker.shared.speak(result + ". " + String(localized: "تحسس الجهاز أو اسأل أحد قبل تستخدمه."))
            } else if !Speaker.shared.play(recording: machine.voiceFile) {
                Speaker.shared.speak("\(result). \(machine.summary)")
            }
        }
    }

    private var result: String {
        switch certainty {
        case .plate: String(localized: "مكتوب عليه \(machine.name)")
        case .shape: String(localized: "\(machine.name). إذا تبي تتأكد صوّر لوحة الجهاز")
        case .guess: String(localized: "أظنه \(machine.name)، مو متأكد")
        }
    }

    private func toggleGuide() {
        if Speaker.shared.isSpeaking {
            Speaker.shared.stop()
        } else {
            // The same recording as the one that played when the machine was found
            if !Speaker.shared.play(recording: machine.voiceFile) {
                Speaker.shared.speak(machine.spokenGuide)
            }
        }
    }

    private var facts: some View {
        VStack(spacing: 0) {
            fact("العضلات", machine.muscles)
            Divider()
            fact("المقعد", machine.seat)
            Divider()
            fact("الوزن", machine.weight)
            Divider()
            fact("أول مرة", machine.firstTime)
        }
    }

    private func fact(_ title: LocalizedStringKey, _ value: String) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 16))
        return layout {
            Text(title)
                .font(.body)
                .foregroundStyle(.secondary)
                .frame(minWidth: 84, alignment: .leading)
            Text(value)
                .font(.body.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("طريقة الاستخدام")
                .font(.title3.weight(.bold))
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(machine.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text((index + 1).arabic)
                        .font(.title.weight(.heavy))
                        .frame(minWidth: 26)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(step.title).font(.body.weight(.semibold))
                        Text(step.detail)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .lineSpacing(4)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}
