import SwiftUI

struct ActivityCard: View {
    let activity: TodayActivity
    let accuracyText: String
    let summary: String

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .footnote) private var dotSize: CGFloat = 10

    var body: some View {
        layout {
            rows
                .frame(maxWidth: .infinity, alignment: .leading)

            ActivityArcs(arcs: [
                .init(progress: activity.minutesProgress, color: .brand),
                .init(progress: activity.caloriesProgress, color: Color(.warmAmber)),
                .init(progress: activity.accuracyProgress, color: Color(.softCream))
            ])
        }
        .padding()
        .background(Color(.cardBackground), in: .rect(cornerRadius: 28))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(summary)
    }

    /// Side by side normally. Stacked when the user picks an accessibility text size.
    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
            : AnyLayout(HStackLayout(spacing: 12))
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("نشاطك اليوم")
                .font(.headline)

            Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 8) {
                row(color: .brand, title: "دقائق التمرين",
                    value: activity.minutes.arabic, goal: "/ \(activity.minutesGoal.arabic)")
                row(color: Color(.warmAmber), title: "السعرات",
                    value: activity.calories.arabic, goal: "/ \(activity.caloriesGoal.arabic)")
                row(color: Color(.softCream), title: "عدّات صحيحة",
                    value: accuracyText, goal: "")
            }
        }
    }

    private func row(color: Color, title: String, value: String, goal: String) -> some View {
        GridRow {
            Circle()
                .fill(color)
                .frame(width: dotSize, height: dotSize)
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)
            HStack(spacing: 4) {
                Text(value)
                    .font(.headline.weight(.heavy))
                    .monospacedDigit()
                Text(goal)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview("لم يبدأ") {
    let viewModel = HomeViewModel.preview(.ready)
    return ActivityCard(activity: viewModel.activity, accuracyText: viewModel.accuracyText, summary: viewModel.activitySummary)
        .padding()
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    let viewModel = HomeViewModel.preview(.done)
    return ActivityCard(activity: viewModel.activity, accuracyText: viewModel.accuracyText, summary: viewModel.activitySummary)
        .padding()
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}
