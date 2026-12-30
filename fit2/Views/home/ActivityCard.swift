import SwiftUI

/// Today's sets and correct reps, under the big Home card. VoiceOver reads it as one sentence.
/// The heart rate and the calories show only after the watch has measured them.
struct ActivityCard: View {
    let activity: TodayActivity
    var onAddHealth: (() -> Void)?      // nil hides the line that asks for Health

    @ScaledMetric(relativeTo: .subheadline) private var dotSize: CGFloat = 11

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                today
                if let health = activity.health {
                    Divider()
                    healthNumbers(health)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(activity.spokenText)

            if let onAddHealth {
                Divider()
                addHealthButton(onAddHealth)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
    }

    private var today: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("نشاطك اليوم")
                .font(.title3.weight(.bold))

            // Side by side when there is room. A larger text size moves the arcs under the numbers.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    numbers
                    Spacer(minLength: 8)
                    arcs
                }
                VStack(alignment: .leading, spacing: 16) {
                    numbers
                    arcs
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var arcs: some View {
        ActivityArcs(outer: activity.setsProgress, inner: activity.accuracy ?? 0)
    }

    /// In the order of the arcs, so the color is never the only link between them.
    private var numbers: some View {
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 9, verticalSpacing: 6) {
            row(color: .brand, title: "المجموعات", value: activity.setsDone.arabic, total: activity.sets)
            row(color: Color(.softCream), title: "عدّات صحيحة", value: activity.accuracyText)
        }
    }

    private func row(color: Color, title: LocalizedStringKey, value: String, total: Int? = nil) -> some View {
        GridRow {
            Circle()
                .fill(color)
                .frame(width: dotSize, height: dotSize)
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(value)
                    .font(.title2.weight(.heavy))
                    .monospacedDigit()
                if let total {
                    Text("من \(total.arabic)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

// MARK: - Health

private extension ActivityCard {
    /// Three numbers side by side. A larger text size puts them under each other.
    func healthNumbers(_ health: WorkoutHealth) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 16) {
                number(activity.minutes, unit: activity.minutes.word(.minute))
                if let heartRate = health.heartRate {
                    Divider()
                    number(heartRate, unit: String(localized: "نبضة/د"))
                }
                Divider()
                number(health.calories, unit: health.calories.word(.calorie))
            }
            .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 12) {
                number(activity.minutes, unit: activity.minutes.word(.minute))
                if let heartRate = health.heartRate { number(heartRate, unit: String(localized: "نبضة/د")) }
                number(health.calories, unit: health.calories.word(.calorie))
            }
        }
    }

    func number(_ value: Int, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value.arabic)
                .font(.title2.weight(.heavy))
                .monospacedDigit()
            Text(unit)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    func addHealthButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: "heart.fill")
                    .font(.title3)
                    .foregroundStyle(Color.brand)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    Text("أضف نبضك وسعراتك")
                        .font(.headline)
                    Text("من تطبيق صحتي")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.forward")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

#Preview("لم يبدأ") {
    ActivityCard(activity: TodayActivity(notStarted: .fullBody)).padding().appEnvironment()
}
#Preview("في المنتصف") {
    ActivityCard(activity: TodayActivity(setsDone: 4, sets: 9, accuracy: 0.95)).padding().appEnvironment()
}
#Preview("مع النبض والسعرات") {
    ActivityCard(activity: .healthSample).padding().appEnvironment()
}
#Preview("يطلب ربط صحتي") {
    ActivityCard(activity: TodayActivity(notStarted: .fullBody), onAddHealth: {}).padding().appEnvironment()
}
#Preview("كلها صحيحة") {
    ActivityCard(activity: TodayActivity(setsDone: 9, sets: 9, accuracy: 1)).padding().appEnvironment()
}
#Preview("خط كبير جدًا") {
    ScrollView { ActivityCard(activity: .healthSample).padding() }
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}

private extension TodayActivity {
    static let healthSample = TodayActivity(setsDone: 4, sets: 9, accuracy: 0.95, minutes: 7,
                                            health: WorkoutHealth(calories: 35, heartRate: 118))
}
