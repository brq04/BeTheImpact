import SwiftUI

/// شاشة شرح طلب الكاميرا (الخطوة 3 من 5)
struct CameraPermissionView: View {
    @State private var viewModel: CameraPermissionViewModel

    init(viewModel: CameraPermissionViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? CameraPermissionViewModel())
    }

    var body: some View {
        ZStack {
            Color.screenBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                StepHeader(
                    step: viewModel.currentStep,
                    totalSteps: viewModel.totalSteps,
                    onBack: viewModel.backTapped,
                    onAccessibility: viewModel.accessibilityTapped
                )

                Text("أحتاج الكاميرا")
                    .font(Typography.title.weight(.bold))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 28)

                Text("لأعدّ معك وأصحّح حركتك. ودونها أعدّ لك بالوقت.")
                    .font(Typography.callout)
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.top, 12)

                cameraBox
                    .padding(.top, 32)

                privacyCard
                    .padding(.top, 12)

                Spacer()

                if viewModel.isCameraOn {
                    PrimaryButton(title: "متابعة", action: viewModel.continueTapped)
                } else {
                    PrimaryButton(title: "اسمح بالكاميرا", action: viewModel.allowTapped)
                    SecondaryButton(title: "ليس الآن", action: viewModel.continueTapped)
                }
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 20)
        }
        .environment(\.layoutDirection, .rightToLeft)
        .onAppear { viewModel.onAppear() }
        .onDisappear { viewModel.onDisappear() }
        // المستخدم الكفيف ما يشوف البث، فنخبره بصوت إن الكاميرا اشتغلت
        .onChange(of: viewModel.isCameraOn) { _, isOn in
            if isOn {
                AccessibilityNotification.Announcement("الكاميرا شغّالة. هكذا أراك").post()
            }
        }
    }

    // MARK: - Parts

    /// مربع الكاميرا: أيقونة وهو ينتظر الإذن، ثم البث الحي
    private var cameraBox: some View {
        ZStack {
            Color.white.opacity(0.06)

            if viewModel.isCameraOn {
                CameraPreview(session: viewModel.session)
            } else {
                Image(systemName: "camera.fill")
                    .font(Typography.largeTitle)
                    .foregroundStyle(.white.opacity(0.3))
            }
        }
        .frame(height: 230)
        .frame(maxWidth: .infinity)
        .clipShape(.rect(cornerRadius: 28))
        .overlay(alignment: .bottomLeading) {
            if viewModel.isCameraOn {
                Label("هكذا أراك", systemImage: "eye")
                    .font(Typography.footnote)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(12)
            }
        }
        // VoiceOver يقول حالة الكاميرا بدل ما يتجاهل المربع
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(viewModel.isCameraOn ? "الكاميرا شغّالة. هكذا أراك" : "الكاميرا لم تُفعَّل بعد")
        .accessibilityAddTraits(.isImage)
    }

    private var privacyCard: some View {
        SettingsCard {
            InfoRow(text: "أحلّل حركتك على جوالك. لا أسجّل ولا أحفظ أي فيديو.", symbol: "lock")
            InfoRow(text: "تمرّن والشاشة مطفأة، وكل شيء يصلك بالصوت.", symbol: "speaker.wave.2.fill")
        }
    }
}

#Preview {
    CameraPermissionView()
}
