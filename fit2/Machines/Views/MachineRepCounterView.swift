import SwiftUI

/// Counts ten reps out loud with the user.
struct MachineRepCounterView: View {
    @State private var viewModel: MachineRepCounterViewModel
    @Environment(\.dismiss) private var dismiss

    init(viewModel: MachineRepCounterViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 24) {
            Text(viewModel.machineName).font(.title.bold())
            Spacer()
            Text("\(viewModel.count)")
                .font(.system(size: 150, weight: .bold, design: .rounded))
                .foregroundStyle(MachineTheme.accent)
                .accessibilityLabel(viewModel.accessibilityCount)
            Text("أعدّ لك كل 4 ثواني، امشِ معي ببطء.")
                .foregroundStyle(MachineTheme.softText)
            Spacer()
            MachineOrangeButton(title: viewModel.isFinished ? "تم" : "إيقاف",
                                icon: viewModel.isFinished ? "checkmark" : "stop.fill") {
                viewModel.stop()
                dismiss()
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(MachineTheme.ink.ignoresSafeArea())
        .task { await viewModel.run() }
        .onDisappear { viewModel.stop() }
    }
}
