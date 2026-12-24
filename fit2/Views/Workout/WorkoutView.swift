import Accessibility
import SwiftUI

struct WorkoutView: View {
    @State var viewModel: WorkoutViewModel
    var onFinish: () -> Void = {}
    var onLeave: () -> Void = {}

    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            ZStack {
                CameraPlaceholder()
                content
            }
            // Demo only: delete this line when the detection code is connected.
            .task { await DemoDetector.run(viewModel) }
            .onChange(of: scenePhase) {
                if scenePhase == .background { viewModel.appWentToBackground() }
            }
            .navigationTitle(viewModel.screenTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if viewModel.showsCloseButton {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("إنهاء التمرين", systemImage: "xmark", action: viewModel.close)
                    }
                }
                if viewModel.isWatchConnected {
                    ToolbarItem(placement: .primaryAction) {
                        Image(systemName: "applewatch")
                            .foregroundStyle(Color(.successGreen))
                            .accessibilityLabel("الساعة متصلة")
                    }
                }
            }
            // Two-finger double tap pauses and resumes, with VoiceOver and without it.
            .accessibilityAction(.magicTap, viewModel.togglePause)
            .gesture(TwoFingerDoubleTap(action: viewModel.togglePause))
            .onChange(of: viewModel.state) { old, _ in announceChange(from: old) }
            .sheet(isPresented: $viewModel.isEndConfirmPresented) {
                EndConfirmView(message: viewModel.endConfirmMessage,
                               skipTitle: viewModel.skipOnlyTitle,
                               onContinue: viewModel.dismissEndConfirm,
                               onSkip: viewModel.skipExercise,
                               onEnd: endWorkout)
                    .presentationDetents([.medium, .large])
                    .appEnvironment()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .counting, .counted, .wrong, .unsure:
            counting
        case .lostFrame:
            LostFrameView(onResume: viewModel.resume, onPause: viewModel.pause)
                .background(.ultraThinMaterial)
        case .paused:
            PausedView(detail: viewModel.pausedDetail, progress: viewModel.setProgress,
                       onResume: viewModel.resume, onRestart: viewModel.restartSet, onEnd: viewModel.close)
                .background(.ultraThinMaterial)
        case .resting:
            RestView(timeText: viewModel.restTimeText, timerLabel: viewModel.restTimerLabel,
                     progress: viewModel.restProgress, finishedText: viewModel.restFinishedText,
                     nextText: viewModel.nextSetText, nextButtonTitle: viewModel.nextButtonTitle,
                     onNext: viewModel.startNextSet, onRestart: viewModel.restartSet)
                .background(.black)
                .task { await viewModel.runRestTimer() }
        case .skipped:
            PlanView(today: viewModel.todayPlan, buttonTitle: viewModel.continueTitle, buttonSymbol: "play.fill",
                     onReturn: viewModel.returnToSkipped, onStart: viewModel.continueAfterSkip)
                .background(.black)
        case .summary:
            SummaryView(summary: viewModel.summary, headline: viewModel.summaryHeadline,
                        title: viewModel.summaryTitle, detail: viewModel.summaryDetail,
                        selectedFeeling: viewModel.feeling,
                        onSelectFeeling: { viewModel.feeling = $0 },
                        onDone: onFinish)
                .background(.black)
        }
    }

    private var counting: some View {
        VStack {
            WorkoutBanner(text: viewModel.feedback.bannerText,
                          symbol: viewModel.feedback.bannerSymbol,
                          tone: viewModel.feedback.tone)
            // Scrolls only when very large text does not fit.
            ViewThatFits(in: .vertical) {
                sheet
                ScrollView { sheet }
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .padding(8)
    }

    private var sheet: some View {
        WorkoutSheet(feedback: viewModel.feedback,
                     repsDone: viewModel.repsDone,
                     repsTarget: viewModel.repsTarget,
                     repsLabel: viewModel.repsLabel,
                     onCountManually: viewModel.countRep,
                     onRestart: viewModel.restartSet,
                     onPause: viewModel.pause,
                     onSkip: viewModel.skipExercise)
    }

    /// Tells VoiceOver users what changed, because the screen changes on its own.
    /// Review this when the voice coach is connected, so the two do not talk over each other.
    private func announceChange(from old: WorkoutState) {
        guard let text = viewModel.announcement(from: old) else { return }
        var message = AttributedString(text)
        message.accessibilitySpeechAnnouncementPriority = viewModel.state == .counted ? .default : .high
        AccessibilityNotification.Announcement(message).post()
    }

    private func endWorkout() {
        viewModel.dismissEndConfirm()
        onLeave()
    }
}

/// Stands in for the live camera until the detection code is connected.
private struct CameraPlaceholder: View {
    var body: some View {
        ZStack {
            Color.black
            VStack(spacing: 12) {
                Image(systemName: "figure.strengthtraining.functional")
                    .font(.largeTitle)
                    .imageScale(.large)
                Text("العدّ هنا تجريبي. الكاميرا لم توصل بعد.")
                    .font(.footnote)
            }
            .foregroundStyle(.secondary)
        }
        .ignoresSafeArea()
    }
}

#Preview("يعدّ") { WorkoutView(viewModel: .preview(.counting)).appEnvironment() }
#Preview("احتُسبت") { WorkoutView(viewModel: .preview(.counted)).appEnvironment() }
#Preview("خطأ") { WorkoutView(viewModel: .preview(.wrong)).appEnvironment() }
#Preview("لم أرها") { WorkoutView(viewModel: .preview(.unsure)).appEnvironment() }
#Preview("خارج الإطار") { WorkoutView(viewModel: .preview(.lostFrame)).appEnvironment() }
#Preview("متوقف") { WorkoutView(viewModel: .preview(.paused)).appEnvironment() }
#Preview("راحة") { WorkoutView(viewModel: .preview(.resting)).appEnvironment() }
#Preview("تخطّيت") { WorkoutView(viewModel: .preview(.skipped)).appEnvironment() }
#Preview("الملخص") { WorkoutView(viewModel: .preview(.summary)).appEnvironment() }
#Preview("خط كبير جدًا") {
    WorkoutView(viewModel: .preview(.counting)).appEnvironment().dynamicTypeSize(.accessibility3)
}
