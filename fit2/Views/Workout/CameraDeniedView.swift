import SwiftUI

/// Shown when the app may not use the camera. Without it there is no counting.
struct CameraDeniedView: View {
    let onOpenSettings: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Image(systemName: "video.slash.fill")
                    .font(.largeTitle)
                    .imageScale(.large)
                    .foregroundStyle(Color(.warmAmber))
                    .padding(.top, 48)
                    .accessibilityHidden(true)

                VStack(spacing: 8) {
                    Text("الكاميرا غير مفعّلة")
                        .font(.title.weight(.bold))
                    Text("أحتاجها لأوجّهك وأعدّ معك. فعّلها من الإعدادات، ثم ارجع إلى التطبيق.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                    Text("أستخدم الصورة على جهازك فقط، ولا أحفظها.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
            }
            .padding(.horizontal, 32)
            .frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .bottom) {
            AppButton(title: "افتح الإعدادات", symbol: "gear", action: onOpenSettings)
                .padding()
        }
    }
}

#Preview {
    CameraDeniedView(onOpenSettings: {})
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    CameraDeniedView(onOpenSettings: {})
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
