import SwiftUI

/// شاشة الساعة: تبقى مفتوحة لتستقبل الاهتزازات من الجوال،
/// وتعرض الحالات الثلاث وتضيء الحالة اللي وصلت الآن
struct ContentView: View {
    private let receiver = WatchHapticReceiver.shared

    /// الحالات الثلاث بنفس مفاتيح الجوال
    private let states: [(key: String, title: LocalizedStringKey)] = [
        ("correctRep", "عدّة صحيحة"),
        ("wrongRep", "عدّة خاطئة"),
        ("setComplete", "انتهت المجموعة")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "applewatch.radiowaves.left.and.right")
                    .foregroundStyle(Color.flameOrange)
                    .accessibilityHidden(true)
                Text("جاهز للاهتزازات")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
            }

            VStack(alignment: .leading, spacing: 6) {
                ForEach(states, id: \.key) { state in
                    stateRow(title: state.title, isActive: receiver.lastPattern == state.key)
                }
            }
        }
        .padding()
        .environment(\.layoutDirection, .rightToLeft)
        .animation(.easeInOut(duration: 0.2), value: receiver.lastPattern)
    }

    /// صف حالة: نقطة ونص، وتضيء بالأخضر لما تصل هذي الحالة
    private func stateRow(title: LocalizedStringKey, isActive: Bool) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(isActive ? Color.green : Color.secondary.opacity(0.4))
                .frame(width: 8, height: 8)
                .accessibilityHidden(true)
            Text(title)
                .font(.footnote)
                .foregroundStyle(isActive ? Color.green : Color.secondary)
        }
        // الإضاءة بالأخضر ما يشوفها الكفيف، فنقولها له: "وصلت الآن"
        .accessibilityElement(children: .combine)
        .accessibilityValue(isActive ? "وصلت الآن" : "")
    }
}

#Preview {
    ContentView()
}
