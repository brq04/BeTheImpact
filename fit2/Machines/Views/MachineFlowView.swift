import SwiftUI

/// Entry point of the gym machines feature. Put it inside a tab.
struct MachineFlowView: View {
    @State private var viewModel: MachineFlowViewModel

    init(viewModel: MachineFlowViewModel = MachineFlowViewModel()) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ZStack {
            MachineTheme.ink.ignoresSafeArea()
            switch viewModel.screen {
            case .home:
                MachineHomeView(viewModel: viewModel.home)
            case .camera:
                if let capture = viewModel.capture {
                    MachineCaptureView(viewModel: capture)
                }
            case .detail:
                if let detail = viewModel.detail {
                    MachineDetailView(viewModel: detail)
                }
            }
        }
        .foregroundStyle(.white)
        // The camera and the explanation use the whole screen.
        .toolbar(viewModel.isHome ? .automatic : .hidden, for: .tabBar)
    }
}

#Preview {
    MachineFlowView()
        .appEnvironment()
}
