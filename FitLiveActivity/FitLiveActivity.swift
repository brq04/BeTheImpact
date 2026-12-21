//
//  FitLiveActivity.swift  (Widget Extension)
//  شكل الـ Live Activity على شاشة القفل، والـ Dynamic Island، وعلى الساعة (Smart Stack)
//  الساعة تعرضه تلقائياً بدون ما نحتاج تطبيق ساعة متثبّت.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct FitLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutActivityAttributes.self) { context in
            WorkoutActivityView(context: context)
                .activityBackgroundTint(Color.black)
                .activitySystemActionForegroundColor(Color.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.attributes.exerciseName)
                        .font(.headline)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(repsLabel(context.state))
                        .font(.title2.bold())
                        .foregroundStyle(Palette.lime)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.cueText)
                        .foregroundStyle(context.state.isError ? Palette.warn : Color.white)
                }
            } compactLeading: {
                Text(repsLabel(context.state))
                    .foregroundStyle(Palette.lime)
            } compactTrailing: {
                Image(systemName: cueIcon(context.state))
                    .foregroundStyle(context.state.isError ? Palette.warn : Palette.lime)
            } minimal: {
                Text("\(context.state.reps)")
                    .foregroundStyle(Palette.lime)
            }
        }
        // يسمح بشكل خاص للساعة (Smart Stack) بدل الشكل الافتراضي
        .supplementalActivityFamilies([.small])
    }
}

// MARK: الشكل الرئيسي (شاشة القفل + الساعة)

struct WorkoutActivityView: View {
    let context: ActivityViewContext<WorkoutActivityAttributes>
    @Environment(\.activityFamily) private var family

    var body: some View {
        switch family {
        case .small:
            watchLayout
        default:
            lockScreenLayout
        }
    }

    /// الشكل على الساعة: صغير ومركّز على العداد والتنبيه
    private var watchLayout: some View {
        HStack(spacing: 8) {
            progressRing(size: 44, lineWidth: 5)
            VStack(alignment: .leading, spacing: 2) {
                Text(context.attributes.exerciseName)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(context.state.cueText)
                    .font(.footnote.bold())
                    .foregroundStyle(context.state.isError ? Palette.warn : Color.white)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
    }

    /// الشكل على شاشة قفل الجوال
    private var lockScreenLayout: some View {
        HStack(spacing: 14) {
            progressRing(size: 56, lineWidth: 6)
            VStack(alignment: .leading, spacing: 4) {
                Text(context.attributes.exerciseName)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(context.state.cueText)
                    .font(.subheadline)
                    .foregroundStyle(context.state.isError ? Palette.warn : Color.white)
            }
            Spacer(minLength: 0)
        }
        .padding()
    }

    private func progressRing(size: CGFloat, lineWidth: CGFloat) -> some View {
        let state = context.state
        let progress: Double = state.target > 0 ? min(Double(state.reps) / Double(state.target), 1) : 0
        return ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.3), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Palette.lime, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(state.reps)")
                .font(.system(size: size * 0.4, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(repsLabel(state))
    }
}

// MARK: مساعدات

private enum Palette {
    static let lime = Color(red: 0.83, green: 1, blue: 0.23)
    static let warn = Color(red: 1, green: 0.9, blue: 0)
}

private func repsLabel(_ state: WorkoutActivityAttributes.ContentState) -> String {
    state.target > 0 ? "\(state.reps)/\(state.target)" : "\(state.reps)"
}

private func cueIcon(_ state: WorkoutActivityAttributes.ContentState) -> String {
    if state.setDone { return "checkmark.circle.fill" }
    if state.isError { return "exclamationmark.triangle.fill" }
    return "figure.strengthtraining.traditional"
}
