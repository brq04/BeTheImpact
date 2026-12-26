//
//  SessionControlsView.swift
//  Session status line and buttons (same commands as the watch).
//

import SwiftUI

struct SessionControlsView: View {
    let status: String
    let actions: [SessionAction]
    let onAction: (WatchCommand) -> Void

    var body: some View {
        VStack(spacing: 8) {
            Text(status)
                .font(.headline)
                .foregroundStyle(.white)

            HStack(spacing: 10) {
                ForEach(actions) { action in
                    Button(action.title) { onAction(action.command) }
                        .font(.headline)
                        .foregroundStyle(action.isPrimary ? Color.black : Color.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(action.isPrimary ? Color.orange : Color.white.opacity(0.2), in: Capsule())
                }
            }
        }
        .padding(12)
        .background(.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 16))
        .environment(\.layoutDirection, .rightToLeft)
    }
}

#Preview {
    SessionControlsView(
        status: "متوقف · ٥ من ١٢",
        actions: [
            SessionAction(title: "كمّل", command: .resume, isPrimary: true),
            SessionAction(title: "إنهاء", command: .end, isPrimary: false)
        ],
        onAction: { _ in }
    )
    .padding()
    .background(.gray)
}
