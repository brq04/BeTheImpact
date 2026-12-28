import SwiftUI
import WidgetKit

/// The coach before the workout, and the app's kettlebell after it. Very large text gets the words alone.
struct TodayWidgetView: View {
    let entry: TodayEntry

    @Environment(\.widgetFamily) private var family
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isWide: Bool { family == .systemMedium }

    var body: some View {
        texts
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(alignment: entry.isDone ? .bottomTrailing : .trailing) {
                if !dynamicTypeSize.isAccessibilitySize { picture }
            }
            .containerBackground(for: .widget) { background }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spokenText)
    }

    // MARK: - Words

    private var verb: String { entry.isDone ? String(localized: "أنهيت") : String(localized: "ابدأ") }

    private var detail: String {
        if entry.isDone { return entry.snapshot.result ?? "" }
        return entry.snapshot.duration ?? String(localized: "اختر خطتك")
    }

    private var spokenText: String { "\(verb) \(String(localized: "تمرين اليوم")). \(detail)" }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                Text(verb)
                Text("تمرين اليوم")
                    .frame(maxWidth: isWide ? nil : 76, alignment: .leading)     // two lines, next to the picture
            }
            .font(isWide ? .title.weight(.heavy) : .title2.weight(.heavy))
            .foregroundStyle(.white)
            .minimumScaleFactor(0.7)

            Spacer(minLength: 0)

            HStack(spacing: 10) {
                Image(systemName: entry.isDone ? "checkmark" : "play.fill")
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(.black)
                    .frame(width: 40, height: 40)
                    .background(entry.isDone ? Color.widgetCream : Color.widgetOrange, in: .circle)
                    .widgetAccentable()
                if isWide {
                    Text(detail)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
    }

    // MARK: - Picture

    @ViewBuilder
    private var picture: some View {
        if entry.isDone {
            Image("WidgetKettlebell")
                .resizable()
                .scaledToFit()
                .frame(height: isWide ? 212 : 150)
                .foregroundStyle(Color.widgetOrange)
                .rotationEffect(.degrees(-14))
                .padding(.trailing, isWide ? -58 : -52)
                .padding(.bottom, isWide ? -40 : -32)
        } else {
            Image("CoachDeadlift")
                .resizable()
                .widgetAccentedRenderingMode(.desaturated)
                .scaledToFit()
                .padding(.vertical, isWide ? 6 : 14)
                .padding(.trailing, isWide ? 20 : 6)
        }
    }

    private var background: some View {
        LinearGradient(colors: [.widgetWarmTop, .widgetWarmBottom], startPoint: .top, endPoint: .bottom)
            .overlay(alignment: .trailing) {
                if !entry.isDone { glow }
            }
    }

    /// The light behind the coach, as on the Home card in the app.
    private var glow: some View {
        EllipticalGradient(colors: [.widgetOrange.opacity(0.9), .widgetOrange.opacity(0.36), .widgetOrange.opacity(0)])
            .frame(width: isWide ? 210 : 170, height: 190)
            .padding(.trailing, isWide ? -46 : -44)
            .padding(.bottom, 40)
    }
}

/// The app's colours. The widget cannot read the app's Assets.
private extension Color {
    static let widgetOrange = Color(red: 1, green: 0.416, blue: 0.122)
    static let widgetCream = Color(red: 1, green: 0.89, blue: 0.761)
    static let widgetWarmTop = Color(red: 0.19, green: 0.145, blue: 0.12)
    static let widgetWarmBottom = Color(red: 0.09, green: 0.07, blue: 0.06)
}

#Preview("صغير", as: .systemSmall) {
    TodayWidget()
} timeline: {
    TodayEntry(date: .now, snapshot: TodaySnapshot(duration: "15 دقيقة"))
    TodayEntry(date: .now, snapshot: TodaySnapshot(duration: "15 دقيقة", finishedAt: .now, result: "87 عدّة صحيحة"))
}

#Preview("عريض", as: .systemMedium) {
    TodayWidget()
} timeline: {
    TodayEntry(date: .now, snapshot: TodaySnapshot(duration: "15 دقيقة"))
    TodayEntry(date: .now, snapshot: TodaySnapshot(duration: "15 دقيقة", finishedAt: .now, result: "87 عدّة صحيحة"))
    TodayEntry(date: .now, snapshot: TodaySnapshot())
}
