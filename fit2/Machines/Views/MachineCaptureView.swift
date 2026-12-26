import SwiftUI

/// Second screen: point the phone at the machine.
struct MachineCaptureView: View {
    @State private var viewModel: MachineCaptureViewModel
    @Environment(\.scenePhase) private var scenePhase

    init(viewModel: MachineCaptureViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                MachineCircleButton(icon: "xmark", label: "إغلاق", action: viewModel.closeTapped)
                Spacer()
                Text("صوّر الجهاز")
                    .foregroundStyle(MachineTheme.softText)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                MachineCircleButton(icon: "figure.arms.open", label: "اسمع شرح الشاشة",
                                    action: viewModel.screenHelpTapped)
            }

            Label(viewModel.hint, systemImage: "speaker.wave.2.fill")
                .font(.headline)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 22)
                .padding(.vertical, 13)
                .machinePanel(radius: 26)

            MachineCameraPreview(session: viewModel.camera.session)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(MachineFrameCorners().stroke(MachineTheme.accent,
                                                      style: StrokeStyle(lineWidth: 4, lineCap: .round)))
                .padding(.horizontal, 8)
                .accessibilityHidden(true)

            Label("النبضات تسرع كل ما صار الجهاز أقرب للنص", systemImage: "iphone.radiowaves.left.and.right")
                .font(.footnote.bold())
                .foregroundStyle(MachineTheme.paleAccent)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(MachineTheme.accent.opacity(0.2), in: Capsule())
            Text("أصوّره بنفسي أول ما يبان كامل.")
                .font(.subheadline)
                .foregroundStyle(MachineTheme.softText)

            Button(action: viewModel.captureTapped) {
                Circle()
                    .fill(.white)
                    .frame(width: 68, height: 68)
                    .padding(10)
                    .overlay(RoundedRectangle(cornerRadius: 32).stroke(.white, lineWidth: 4))
            }
            .accessibilityLabel("صوّر الآن")

            Text("ما عرفته؟ أقول لك بالصوت وش تسوي.")
                .font(.subheadline)
                .foregroundStyle(MachineTheme.softText)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(MachineTheme.screenBackground.ignoresSafeArea())
        .task { await viewModel.start() }
        .onDisappear { viewModel.stop() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { viewModel.sceneEnteredBackground() }
            if phase == .active { viewModel.sceneBecameActive() }
        }
        .sheet(isPresented: $viewModel.needsKey, onDismiss: viewModel.keySheetDismissed) {
            MachineKeySetupView(viewModel: MachineKeySetupViewModel(onSaved: viewModel.keySaved))
                .foregroundStyle(.white)
                .environment(\.layoutDirection, .rightToLeft)
                .preferredColorScheme(.dark)
        }
    }
}
