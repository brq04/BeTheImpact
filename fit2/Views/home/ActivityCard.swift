import SwiftUI

struct ActivityCard: View {
    let activity: TodayActivity
    let accuracyText: String
    let summary: String

    @ScaledMetric(relativeTo: .footnote) private var dotSize: CGFloat = 10

    var body: some View {
        AdaptiveStack {
            rows
                .frame(maxWidth: .infinity, alignment: .leading)

            ActivityArcs(arcs: arcs)
        }
        .padding()
        .background(Color(.cardBackground), in: .rect(cornerRadius: 28))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(summary)
    }

    private var arcs: [ActivityArcs.Arc] {
        var arcs = [ActivityArcs.Arc(progress: activity.minutesProgress, color: .brand)]
        if activity.calories != nil {
            arcs.append(.init(progress: activity.caloriesProgress, color: Color(.warmAmber)))
        }
        arcs.append(.init(progress: activity.accuracyProgress, color: Color(.softCream)))
        return arcs
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("نشاطك اليوم")
                .font(.headline)

            Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 8) {
                row(color: .brand, title: "دقائق التمرين",
                    value: activity.minutes.arabic, goal: activity.minutesGoal.map { "/ \($0.arabic)" } ?? "")
                if let calories = activity.calories {
                    row(color: Color(.warmAmber), title: "السعرات",
                        value: calories.arabic, goal: "/ \(activity.caloriesGoal.arabic)")
                }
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

#Preview("مع السعرات من صحة") {
    let activity = TodayActivity(minutes: 14, minutesGoal: 25, calories: 120, caloriesGoal: 300, accuracy: 92)
    return ActivityCard(activity: activity, accuracyText: "92%", summary: "")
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
