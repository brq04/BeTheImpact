//
//  WatchScreens.swift  (watchOS)
//  شاشات الساعة السبع حسب التصميم:
//  جاهز · العدّ · التصحيح · الراحة · متوقف · خلصت · الجوال بعيد
//
//  كل شاشة تاخذ بيانات عادية (مو مربوطة بالاتصال)، عشان تنعرض في الـ Preview بسهولة.
//

import SwiftUI

// MARK: - الألوان والمساعدات

enum WatchTheme {
    static let orange = Color(red: 1.0, green: 0.45, blue: 0.1)
    static let red = Color(red: 0.85, green: 0.12, blue: 0.05)
    static let card = Color(white: 0.17)
    static let track = Color(white: 0.25)
}

/// أرقام عربية (١٢٣)
func ar(_ n: Int) -> String {
    n.formatted(.number.locale(Locale(identifier: "ar@numbers=arab")).grouping(.never))
}

/// "تصحيح واحد / تصحيحين / ٣ تصحيحات"
func correctionsLabel(_ n: Int) -> String {
    switch n {
    case 0: return "بدون تصحيح"
    case 1: return "تصحيح واحد بس"
    case 2: return "تصحيحين بس"
    case 3...10: return "\(ar(n)) تصحيحات"
    default: return "\(ar(n)) تصحيح"
    }
}

// MARK: - مكونات مشتركة

/// السطر الصغير فوق كل شاشة
struct TopBar: View {
    var leading: String
    var leadingColor: Color = WatchTheme.orange
    var leadingIcon: String? = nil
    var trailing: String? = nil
    var trailingIcon: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            HStack(spacing: 2) {
                if let leadingIcon { Image(systemName: leadingIcon) }
                Text(leading)
            }
            .foregroundStyle(leadingColor)
            Spacer(minLength: 4)
            if let trailing {
                HStack(spacing: 2) {
                    Text(trailing)
                    if let trailingIcon { Image(systemName: trailingIcon) }
                }
                .foregroundStyle(.secondary)
            }
        }
        .font(.caption2.bold())
        .lineLimit(1)
    }
}

struct PillButtonStyle: ButtonStyle {
    var primary: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(primary ? Color.black : Color.white)
            .frame(maxWidth: .infinity, minHeight: 40)
            .background(primary ? WatchTheme.orange : WatchTheme.card, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// حلقة التقدّم الدائرية
struct ProgressRing<Center: View>: View {
    var progress: Double
    var color: Color = WatchTheme.orange
    var lineWidth: CGFloat = 9
    @ViewBuilder var center: Center

    var body: some View {
        ZStack {
            Circle()
                .stroke(WatchTheme.track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.3), value: progress)
            center
        }
    }
}

// MARK: - ١. جاهز

struct ReadyScreen: View {
    let snapshot: SessionSnapshot
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Spacer(minLength: 0)
            Image(systemName: "flame.fill")
                .font(.system(size: 34))
                .foregroundStyle(WatchTheme.orange)
                .accessibilityHidden(true)
            Text(snapshot.exerciseName)
                .font(.title3.bold())
            Text("\(ar(snapshot.totalSets)) مجموعات × \(ar(snapshot.repsPerSet))")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Button("ابدأ", action: onStart)
                .buttonStyle(PillButtonStyle(primary: true))
                .handGestureShortcut(.primaryAction)
                .accessibilityHint("يبدأ التمرين. الساعة بتهتز مع كل تكرار")
        }
        .accessibilityElement(children: .contain)
    }
}

// MARK: - ٢. العدّ

struct CountingScreen: View {
    let snapshot: SessionSnapshot
    let heartRate: Int?
    let onPause: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            TopBar(
                leading: "المجموعة \(ar(snapshot.set))/\(ar(snapshot.totalSets))",
                trailing: heartRate.map { ar($0) },
                trailingIcon: heartRate == nil ? nil : "heart.fill"
            )
            ProgressRing(progress: Double(snapshot.reps) / Double(max(snapshot.repsPerSet, 1))) {
                VStack(spacing: -4) {
                    Text(ar(snapshot.reps))
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .contentTransition(.numericText())
                    Text("من \(ar(snapshot.repsPerSet))")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: 104, maxHeight: 104)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(snapshot.reps) من \(snapshot.repsPerSet)، المجموعة \(snapshot.set) من \(snapshot.totalSets)")
            .accessibilityAddTraits(.updatesFrequently)
            Spacer(minLength: 0)
            Button(action: onPause) {
                Label("وقّف", systemImage: "pause.fill")
            }
            .buttonStyle(PillButtonStyle(primary: false))
            .handGestureShortcut(.primaryAction)
        }
    }
}

// MARK: - ٣. التصحيح (شاشة حمراء كاملة)

struct CorrectionScreen: View {
    let correction: WatchSessionManager.Correction
    let snapshot: SessionSnapshot

    private var arrow: String {
        switch correction.cue {
        case .goLower: return "arrow.down"
        case .fixUp: return "arrow.up"
        default: return "exclamationmark"
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            Text("تصحيح بالصوت")
                .font(.caption2.bold())
                .foregroundStyle(.white.opacity(0.85))
            Spacer(minLength: 0)
            Image(systemName: arrow)
                .font(.system(size: 40, weight: .heavy))
                .accessibilityHidden(true)
            Text(correction.text)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 0)
            Text("العدّة \(ar(snapshot.reps)) من \(ar(snapshot.repsPerSet))")
                .font(.footnote.bold())
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity)
                .background(.black.opacity(0.35), in: Capsule())
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Rectangle()
                .fill(WatchTheme.red.gradient)
                .padding(-20)
                .ignoresSafeArea()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("تصحيح: \(correction.text)")
    }
}

// MARK: - ٤. الراحة

struct RestScreen: View {
    let snapshot: SessionSnapshot
    let onSkip: () -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let remaining = max(0, Int((snapshot.restEndsAt ?? context.date).timeIntervalSince(context.date).rounded(.up)))
            VStack(spacing: 6) {
                TopBar(
                    leading: "راحة",
                    trailing: "بعدها \(ar(min(snapshot.set + 1, snapshot.totalSets)))/\(ar(snapshot.totalSets))"
                )
                ProgressRing(progress: Double(remaining) / Double(max(snapshot.restDuration, 1))) {
                    VStack(spacing: -4) {
                        Text(ar(remaining))
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .contentTransition(.numericText(countsDown: true))
                        Text("ثانية")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: 96, maxHeight: 96)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("راحة، باقي \(remaining) ثانية")
                Text("بنبّهك قبل النهاية بـ ١٠ ثواني")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Button("تخطّي الراحة", action: onSkip)
                    .buttonStyle(PillButtonStyle(primary: false))
            }
        }
    }
}

// MARK: - ٥. متوقف

struct PausedScreen: View {
    let snapshot: SessionSnapshot
    let onResume: () -> Void
    let onEnd: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            TopBar(
                leading: "متوقف",
                leadingColor: .white,
                leadingIcon: "pause.fill",
                trailing: "\(ar(snapshot.reps)) من \(ar(snapshot.repsPerSet))"
            )
            ProgressRing(progress: 1, color: Color(white: 0.45), lineWidth: 7) {
                Image(systemName: "pause.fill")
                    .font(.system(size: 26))
            }
            .frame(maxWidth: 66, maxHeight: 66)
            .accessibilityHidden(true)
            Spacer(minLength: 0)
            Button(action: onResume) {
                Label("كمّل", systemImage: "play.fill")
            }
            .buttonStyle(PillButtonStyle(primary: true))
            .handGestureShortcut(.primaryAction)
            Button("إنهاء", action: onEnd)
                .buttonStyle(PillButtonStyle(primary: false))
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("متوقف عند \(snapshot.reps) من \(snapshot.repsPerSet)")
    }
}

// MARK: - ٦. خلصت

struct DoneScreen: View {
    let snapshot: SessionSnapshot
    let onFinish: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            TopBar(
                leading: "خلصت",
                trailing: correctionsLabel(snapshot.corrections)
            )
            Spacer(minLength: 0)
            Image(systemName: "flame.fill")
                .font(.system(size: 30))
                .foregroundStyle(WatchTheme.orange)
                .accessibilityHidden(true)
            Text("\(ar(snapshot.goodReps)) من \(ar(snapshot.totalTarget))")
                .font(.title2.bold())
            Text("عدّة صحيحة")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Button("تم", action: onFinish)
                .buttonStyle(PillButtonStyle(primary: true))
                .handGestureShortcut(.primaryAction)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("خلصت التمرين. \(snapshot.goodReps) من \(snapshot.totalTarget) عدّة صحيحة. \(correctionsLabel(snapshot.corrections))")
    }
}

// MARK: - ٧. الجوال بعيد

struct PhoneFarScreen: View {
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Spacer(minLength: 0)
            Image(systemName: "iphone.slash")
                .font(.system(size: 30))
                .foregroundStyle(WatchTheme.orange)
                .accessibilityHidden(true)
            Text("الجوال بعيد")
                .font(.headline)
            Text("قرّبي الجوال، وهو يعدّ معك بالصوت")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button("تم", action: onDismiss)
                .buttonStyle(PillButtonStyle(primary: false))
                .handGestureShortcut(.primaryAction)
        }
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Previews

private extension SessionSnapshot {
    static func preview(_ phase: SessionPhase) -> SessionSnapshot {
        var s = SessionSnapshot()
        s.phase = phase
        s.reps = 8
        s.set = 2
        s.goodReps = 29
        s.corrections = 2
        s.restEndsAt = Date().addingTimeInterval(42)
        return s
    }
}

#Preview("جاهز") { ReadyScreen(snapshot: .preview(.ready), onStart: {}).environment(\.layoutDirection, .rightToLeft) }
#Preview("العدّ") { CountingScreen(snapshot: .preview(.counting), heartRate: 128, onPause: {}).environment(\.layoutDirection, .rightToLeft) }
#Preview("التصحيح") {
    CorrectionScreen(correction: .init(text: "انزل أكثر", cue: .goLower), snapshot: .preview(.counting))
        .containerBackground(WatchTheme.red.gradient, for: .navigation)
        .environment(\.layoutDirection, .rightToLeft)
}
#Preview("الراحة") { RestScreen(snapshot: .preview(.rest), onSkip: {}).environment(\.layoutDirection, .rightToLeft) }
#Preview("متوقف") { PausedScreen(snapshot: .preview(.paused), onResume: {}, onEnd: {}).environment(\.layoutDirection, .rightToLeft) }
#Preview("خلصت") { DoneScreen(snapshot: .preview(.done), onFinish: {}).environment(\.layoutDirection, .rightToLeft) }
#Preview("الجوال بعيد") { PhoneFarScreen(onDismiss: {}).environment(\.layoutDirection, .rightToLeft) }
