import SwiftUI

struct MachineCircleButton: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(Color.white.opacity(0.12), in: Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.15)))
        }
        .accessibilityLabel(label)
    }
}

struct MachineOrangeButton: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.title3.bold())
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity, minHeight: 60)
                .background(
                    LinearGradient(colors: [Color(red: 1, green: 0.58, blue: 0.33),
                                            Color(red: 0.96, green: 0.38, blue: 0.05)],
                                   startPoint: .top, endPoint: .bottom),
                    in: Capsule())
                .shadow(color: MachineTheme.accent.opacity(0.35), radius: 14, y: 8)
        }
    }
}
