import SwiftUI
import Combine
import UIKit
import CoreImage
import CoreText
@preconcurrency import CoreML
@preconcurrency import Vision
@preconcurrency import AVFoundation

struct GymHomeView: View {
    let openCamera: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    Text("أجهزة النادي")
                        .font(.appTitle)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    CircleButton(icon: "speaker.wave.2.fill", label: "اسمع شرح الشاشة") {
                        Speaker.shared.speak(String(localized: "أنت في شاشة أجهزة النادي. اضغط اعرف الجهاز، ووجّه الجوال على اللوحة اللي مكتوب عليها اسم الجهاز، وغالبا تكون على عمود الأوزان. أول ما أقراها، أقول لك اسمه وطريقة استخدامه. وقف مكانك وأنت توجّه الجوال، ولا تمشي."))
                    }
                }
                MachineSketch()
                    .frame(maxWidth: .infinity)
                    .frame(height: 300)
                    .background(
                        RadialGradient(colors: [Color.white.opacity(0.10), Color.white.opacity(0.02)],
                                       center: .top, startRadius: 10, endRadius: 320),
                        in: RoundedRectangle(cornerRadius: 28)
                    )
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 8) {
                    Text("وش الجهاز اللي قدامك؟")
                        .font(.appHeading)
                        .accessibilityAddTraits(.isHeader)
                    Text("وجّه الجوال على لوحة الجهاز، وأقرا لك اسمه وطريقة استخدامه.")
                        .font(.appBody)
                        .foregroundStyle(Color.softText)
                        .lineSpacing(4)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            GymPrimaryButton(title: "اعرف الجهاز", icon: "camera.fill", action: openCamera)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.ink)
        }
    }
}

/// رسمة خطية بسيطة لجهاز، مثل التصميم
struct MachineSketch: View {
    var body: some View {
        MachineSketchShape()
            .stroke(Color.white.opacity(0.82), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            .aspectRatio(200 / 150, contentMode: .fit)
            .padding(36)
    }
}

struct MachineSketchShape: Shape {
    func path(in rect: CGRect) -> Path {
        // الرسمة مرسومة على مساحة 200 × 150 ونكبّرها على قد المكان
        let sx = rect.width / 200, sy = rect.height / 150
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * sx, y: rect.minY + y * sy) }
        var path = Path()
        // القاعدة
        path.move(to: p(22, 132)); path.addLine(to: p(190, 132))
        // الهيكل
        path.move(to: p(42, 132)); path.addLine(to: p(68, 78))
        path.addLine(to: p(132, 78)); path.addLine(to: p(154, 132))
        // المسند
        path.move(to: p(68, 78)); path.addLine(to: p(58, 50)); path.addLine(to: p(34, 50))
        // الذراع والبكرة
        path.move(to: p(132, 78)); path.addLine(to: p(172, 22))
        path.addEllipse(in: CGRect(origin: p(171, 14), size: CGSize(width: 9 * sx, height: 9 * sy)))
        path.move(to: p(175.5, 23)); path.addLine(to: p(175.5, 80)); path.addLine(to: p(165, 83))
        // لوح الأوزان
        path.addRect(CGRect(origin: p(82, 96), size: CGSize(width: 34 * sx, height: 20 * sy)))
        return path
    }
}
