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
                    .font(Typography.largeTitle.weight(.heavy))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 28)

                Text("لأعدّ معك وأصحّح حركتك. ودونها أعدّ لك بالوقت.")
                    .font(Typography.body)
                    .foregroundStyle(.secondary)
                    .padding(.top, 12)

                cameraBox
                    .padding(.top, 32)

                privacyCard
                    .padding(.top, 12)

                Spacer()

                VStack(spacing: 8) {
                    if viewModel.isCameraOn {
                        AppButton(title: "متابعة", action: viewModel.continueTapped)
                    } else {
                        AppButton(title: "اسمح بالكاميرا", action: viewModel.allowTapped)
                        AppButton(title: "ليس الآن", kind: .secondary, action: viewModel.continueTapped)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 20)
        }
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
            Color(.cardBackground)

            if viewModel.isCameraOn {
                CameraPreview(session: viewModel.session)
            } else {
                Image(systemName: "camera.fill")
                    .font(Typography.largeTitle)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(height: 212)
        .frame(maxWidth: .infinity)
        .clipShape(.rect(cornerRadius: .cardCorner))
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
        .appEnvironment()
}
