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
                    ActivityTitle(context: context)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    ActivityNumber(state: context.state, font: .title.weight(.heavy))
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if context.state.phase == .paused { ContinueLabel() }
                }
            } compactLeading: {
                Image(systemName: context.state.phase.symbol)
                    .foregroundStyle(context.state.phase.tint)
            } compactTrailing: {
                ShortNumber(state: context.state)
            } minimal: {
                ShortNumber(state: context.state)
            }
        }
        // يسمح بشكل خاص للساعة (Smart Stack) بدل الشكل الافتراضي
        .supplementalActivityFamilies([.small])
    }
}

// MARK: الشكل الرئيسي (شاشة القفل + الساعة)

/// الضغط في أي مكان يفتح التطبيق على التمرين نفسه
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

    /// الشكل على الساعة: صغير ومركّز على الرقم
    private var watchLayout: some View {
        HStack(spacing: 8) {
            ActivityTitle(context: context, isSmall: true)
            Spacer(minLength: 0)
            ShortNumber(state: context.state)
                .font(.title2.weight(.heavy))
        }
        .accessibilityElement(children: .combine)
    }

    /// الشكل على شاشة قفل الجوال
    private var lockScreenLayout: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                ActivityTitle(context: context)
                Spacer(minLength: 0)
                ActivityNumber(state: context.state, font: .system(size: 44, weight: .heavy))
            }
            if context.state.phase == .paused { ContinueLabel() }
        }
        .padding()
        .accessibilityElement(children: .combine)       // وقفة واحدة مع VoiceOver
    }
}

// MARK: الأجزاء

/// "متوقف"، وتحتها "سكوات، المجموعة 2 من 3"
private struct ActivityTitle: View {
    let context: ActivityViewContext<WorkoutActivityAttributes>
    var isSmall = false

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 8) {
                if context.state.phase == .paused && !isSmall {
                    Image(systemName: "pause.fill")
                        .font(.footnote.weight(.black))
                        .foregroundStyle(.black)
                        .padding(6)
                        .background(Palette.cream, in: .circle)
                        .accessibilityHidden(true)
                }
                title
                    .font(isSmall ? .footnote.weight(.bold) : .title3.weight(.heavy))
                    .foregroundStyle(.white)
            }
            Text(verbatim: context.state.detail)
                .font(isSmall ? .caption2 : .subheadline.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    private var title: Text {
        switch context.state.phase {
        case .counting: Text(verbatim: context.attributes.exerciseName)
        case .paused: Text("متوقف")
        case .resting: context.isStale ? Text("انتهت الراحة") : Text("راحة")
        }
    }
}

/// "8 من 12"، أو عدّاد الراحة
private struct ActivityNumber: View {
    let state: WorkoutActivityAttributes.ContentState
    let font: Font

    var body: some View {
        if let restEndsAt = state.restEndsAt {
            Countdown(end: restEndsAt)
                .font(font)
                .frame(maxWidth: 120)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(verbatim: String(state.reps))
                    .font(font)
                    .monospacedDigit()
                Text("من \(String(state.target))")
                    .font(.subheadline.weight(.bold))
            }
            .foregroundStyle(.white)
        }
    }
}

/// الرقم وحده، للأماكن الضيقة
private struct ShortNumber: View {
    let state: WorkoutActivityAttributes.ContentState

    var body: some View {
        if let restEndsAt = state.restEndsAt {
            Countdown(end: restEndsAt)
                .frame(maxWidth: 48)
        } else {
            Text(verbatim: String(state.reps))
                .monospacedDigit()
                .foregroundStyle(state.phase.tint)
        }
    }
}

/// ينزل وحده حتى لو التطبيق مغلق، ويقف عند 0:00. الأرقام 1 2 3 مثل بقية التطبيق
private struct Countdown: View {
    let end: Date

    var body: some View {
        Text(timerInterval: min(.now, end)...end, countsDown: true, showsHours: false)
            .monospacedDigit()
            .multilineTextAlignment(.trailing)
            .foregroundStyle(.white)
            .environment(\.locale, Locale(identifier: "en_US_POSIX"))
    }
}

/// شكل زر فقط: الضغط على شاشة القفل كلها يفتح التطبيق
private struct ContinueLabel: View {
    var body: some View {
        Text("تابع التمرين")
            .font(.headline)
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(Palette.orange, in: .capsule)
    }
}

// MARK: الألوان

/// ألوان التطبيق. الـ extension ما يقرأ Assets التطبيق
private enum Palette {
    static let orange = Color(red: 1, green: 0.416, blue: 0.122)
    static let cream = Color(red: 1, green: 0.89, blue: 0.761)
}

private extension WorkoutActivityAttributes.ContentState.Phase {
    var tint: Color { self == .paused ? Palette.cream : Palette.orange }

    var symbol: String {
        switch self {
        case .counting: "figure.strengthtraining.traditional"
        case .paused: "pause.fill"
        case .resting: "timer"
        }
    }
}

// MARK: Previews

private extension WorkoutActivityAttributes {
    static let sample = WorkoutActivityAttributes(exerciseName: "سكوات")
}

private extension WorkoutActivityAttributes.ContentState {
    static let counting = Self(phase: .counting, detail: "المجموعة 2 من 3", reps: 8, target: 12)
    static let paused = Self(phase: .paused, detail: "سكوات، المجموعة 2 من 3", reps: 8, target: 12)
    static let resting = Self(phase: .resting, detail: "بعدها: المجموعة 3 من 3", reps: 12, target: 12,
                              restEndsAt: .now.addingTimeInterval(42))
}

#Preview("شاشة القفل", as: .content, using: WorkoutActivityAttributes.sample) {
    FitLiveActivity()
} contentStates: {
    WorkoutActivityAttributes.ContentState.counting
    WorkoutActivityAttributes.ContentState.paused
    WorkoutActivityAttributes.ContentState.resting
}
