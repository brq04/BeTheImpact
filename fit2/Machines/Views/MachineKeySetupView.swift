import SwiftUI

/// One-time sheet to paste the private Roboflow key.
struct MachineKeySetupView: View {
    @State private var viewModel: MachineKeySetupViewModel

    init(viewModel: MachineKeySetupViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("ربط الموديل")
                .font(.title.bold())
                .accessibilityAddTraits(.isHeader)
            Text(viewModel.message)
                .foregroundStyle(MachineTheme.softText)
            SecureField("Private API Key", text: $viewModel.key)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(16)
                .machinePanel()
            Button("لصق", action: viewModel.pasteTapped)
                .font(.headline)
                .foregroundStyle(MachineTheme.accent)
            MachineOrangeButton(title: "حفظ", icon: "checkmark", action: viewModel.saveTapped)
            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(MachineTheme.ink.ignoresSafeArea())
    }
}
