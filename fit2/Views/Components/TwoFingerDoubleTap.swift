import SwiftUI
import UIKit

/// Two fingers, two taps, anywhere on the screen.
/// With VoiceOver on, the same gesture arrives as the "magic tap" instead.
struct TwoFingerDoubleTap: UIGestureRecognizerRepresentable {
    let action: () -> Void

    func makeUIGestureRecognizer(context: Context) -> UITapGestureRecognizer {
        let recognizer = UITapGestureRecognizer()
        recognizer.numberOfTouchesRequired = 2
        recognizer.numberOfTapsRequired = 2
        return recognizer
    }

    func handleUIGestureRecognizerAction(_ recognizer: UITapGestureRecognizer, context: Context) {
        action()
    }
}

#Preview {
    @Previewable @State var count = 0
    Text("نقرتان بإصبعين: \(count)")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(.rect)
        .gesture(TwoFingerDoubleTap { count += 1 })
        .appEnvironment()
}
