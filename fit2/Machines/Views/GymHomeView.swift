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
                        .font(.largeTitle.weight(.heavy))
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                }
                Image(decorative: "GymRoom")
                    .resizable()
                    .scaledToFit()
                    .clipShape(.rect(cornerRadius: .cardCorner))
                VStack(alignment: .leading, spacing: 8) {
                    Text("وش الجهاز اللي قدامك؟")
                        .font(.title3.weight(.bold))
                        .accessibilityAddTraits(.isHeader)
                    Text("وجّه الجوال على لوحة الجهاز، وأقرا لك اسمه وطريقة استخدامه.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .lineSpacing(4)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            AppButton(title: "تعرّف على الجهاز", symbol: "camera.fill", action: openCamera)
                .padding(.horizontal)
                .padding(.vertical, 12)
                .background(Color.screenBackground)
        }
    }
}

#Preview {
    GymHomeView(openCamera: {})
        .appEnvironment()
}
