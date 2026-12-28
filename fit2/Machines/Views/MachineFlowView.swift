import SwiftUI

/// Entry point of the gym machines feature. Put it inside a tab.
/// Works offline: the model is inside the app, and no picture leaves the phone.
struct MachineFlowView: View {
    private enum Screen { case home, camera, machine }

    @State private var screen = Screen.home
    @State private var machine: Machine?
    @State private var certainty = GymCertainty.plate

    init() { _ = GymAppFont.register }

    var body: some View {
        ZStack {
            Color.ink.ignoresSafeArea()
            switch screen {
            case .home:
                GymHomeView(openCamera: { open(.camera) })
            case .camera:
                CaptureView(close: { open(.home) }, found: { result, sure in
                    machine = result
                    certainty = sure
                    open(.machine)
                })
            case .machine:
                if let machine {
                    MachineView(machine: machine, certainty: certainty,
                                back: { open(.home) }, openCamera: { open(.camera) })
                }
            }
        }
        .foregroundStyle(.white)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
        // The camera and the explanation use the whole screen.
        .toolbar(screen == .home ? .automatic : .hidden, for: .tabBar)
    }

    private func open(_ next: Screen) {
        Speaker.shared.stop()
        screen = next
    }
}

#Preview {
    MachineFlowView()
}
