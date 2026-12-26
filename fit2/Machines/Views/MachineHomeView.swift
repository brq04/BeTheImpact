import SwiftUI

/// First screen: "أجهزة النادي".
struct MachineHomeView: View {
    let viewModel: MachineHomeViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                VStack(spacing: 8) {
                    HStack {
                        Text("أجهزة النادي")
                            .font(.largeTitle.bold())
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        MachineCircleButton(icon: "figure.arms.open", label: "اسمع شرح الشاشة",
                                            action: viewModel.screenHelpTapped)
                    }
                    MachineSilhouetteView()
                        .frame(height: 170)
                        .padding(.bottom, 50)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .background(MachineHeroBackground())

                VStack(alignment: .leading, spacing: 14) {
                    Text("أي جهاز قدامك؟")
                        .font(.title.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text("صوّره، وأقول لك وش هو وكيف تستخدمه.")
                        .foregroundStyle(MachineTheme.softText)
                    row("camera.fill", "وجّه الجوال على الجهاز")
                    Divider().overlay(Color.white.opacity(0.1))
                    row("iphone.radiowaves.left.and.right", "النبضات تسرع لين يصير في النص")
                    Divider().overlay(Color.white.opacity(0.1))
                    row("speaker.wave.2.fill", "أعرّفك عليه وأشرح لك")
                    MachineOrangeButton(title: "صوّر الجهاز", icon: "camera.fill",
                                        action: viewModel.openCameraTapped)
                        .padding(.top, 8)
                }
                .padding(20)
                .machinePanel(radius: 28)
                .padding(.horizontal, 12)
                .padding(.top, -34)
                .padding(.bottom, 24)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private func row(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundStyle(MachineTheme.accent)
                .frame(width: 28)
                .accessibilityHidden(true)
            Text(text)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    MachineHomeView(viewModel: MachineHomeViewModel())
        .background(MachineTheme.ink)
        .appEnvironment()
}
