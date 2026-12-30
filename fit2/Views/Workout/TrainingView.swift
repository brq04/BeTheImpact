import Accessibility
import SwiftUI
import UIKit

/// The whole workout: explanation, camera, rest and summary.
struct TrainingView: View {
    @State var viewModel: TrainingViewModel
    var onFinish: () -> Void = {}
    var onLeave: () -> Void = {}

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn

    var body: some View {
        NavigationStack {
            ZStack {
                CameraLayer(viewModel: viewModel)
                    .accessibilityHidden(true)
                content
            }
            .navigationTitle(viewModel.screenTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarItems }
            // The two VoiceOver gestures: a two-finger double tap pauses, and a two-finger "Z" goes back.
            .accessibilityAction(.magicTap, viewModel.togglePause)
            .accessibilityAction(.escape, goBack)
            .onChange(of: isVoiceOverOn, initial: true) { viewModel.isVoiceOverOn = isVoiceOverOn }
            .onChange(of: viewModel.eventCount, initial: true, announce)
            .task(id: viewModel.eventCount) { await viewModel.clearFeedback() }
            .onChange(of: scenePhase, phaseChanged)
            .onChange(of: viewModel.state, initial: true, checkCamera)
            .onChange(of: viewModel.state, closeIfNothingWasDone)
            .onChange(of: viewModel.exitRequest) { _, request in
                guard let request else { return }
                viewModel.exitRequest = nil
                if request == .finish { onFinish() } else { onLeave() }
            }
            .onChange(of: viewModel.keepsScreenOn, initial: true) {
                UIApplication.shared.isIdleTimerDisabled = viewModel.keepsScreenOn
            }
            .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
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

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        if viewModel.showsCloseButton {
            ToolbarItem(placement: .cancellationAction) {
                Button(viewModel.closeTitle, systemImage: "xmark", action: closeTapped)
            }
        }
        if viewModel.isWatchConnected {
            ToolbarItem(placement: .primaryAction) {
                Image(systemName: "applewatch")
                    .foregroundStyle(Color(.successGreen))
                    .accessibilityLabel("الساعة متصلة")
            }
        }
        if viewModel.showsMuteButton {
            ToolbarItem(placement: .primaryAction) {
                Button(viewModel.muteTitle,
                       systemImage: viewModel.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill") {
                    viewModel.isMuted.toggle()
                }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .learning:
            LearnView(exercise: viewModel.exercise, playsExplanation: false, onStart: viewModel.startPositioning)
                .background(.black)
        case .positioning, .lostFrame:
            overCamera { guideSheet }
        case .cameraDenied:
            CameraDeniedView(onOpenSettings: openSettings)
                .background(.black)
        case .counting, .counted, .wrong, .unsure:
            VStack {
                if let text = viewModel.feedback.bannerText {
                    WorkoutBanner(text: text, symbol: viewModel.feedback.bannerSymbol, tone: viewModel.feedback.tone)
                }
                overCamera { countingSheet }
            }
            .overlay { ToneFrame(tone: viewModel.feedback.tone) }
        case .paused where viewModel.isEndedEarly:
            SummaryView(summary: viewModel.summary, headline: viewModel.summaryHeadline, isEndedEarly: true, onDone: onLeave)
                .background(.black)
        case .paused:
            PausedView(detail: viewModel.positionText, repsDone: viewModel.repsDone, repsTarget: viewModel.repsTarget,
                       repsLabel: viewModel.repsLabel,
                       onResume: viewModel.resume, onRestart: viewModel.restartSet, onEnd: closeTapped)
                .background(.ultraThinMaterial)
        case .resting:
            RestView(secondsLeft: viewModel.rest.secondsLeft, unitText: viewModel.restUnitText,
                     timerLabel: viewModel.restTimerLabel, progress: viewModel.rest.progress,
                     finishedText: viewModel.restFinishedText, nextText: viewModel.nextSetText,
                     nextButtonTitle: viewModel.nextButtonTitle, nextButtonSymbol: viewModel.nextButtonSymbol,
                     isNewExerciseNext: !viewModel.isNextSetSameExercise,
                     onNext: viewModel.startNextSet, onExtend: viewModel.extendRest,
                     onRestart: viewModel.restartSet)
                .background(.black)
                .task { await viewModel.runRestTimer() }
        case .skipped:
            PlanView(today: viewModel.todayPlan, buttonTitle: viewModel.continueTitle,
                     onReturn: viewModel.returnToSkipped, onChoose: viewModel.chooseExercise(id:),
                     onStart: viewModel.continueAfterSkip)
                .background(.black)
        case .summary:
            SummaryView(summary: viewModel.summary, headline: viewModel.summaryHeadline, onDone: onFinish)
                .background(.black)
        }
    }

    private var guideSheet: some View {
        GuideSheet(instruction: viewModel.instruction, symbol: viewModel.guideSymbol,
                   note: viewModel.guideNote, isLost: viewModel.isLost,
                   onRestartGuide: viewModel.restartGuide, onPause: viewModel.pause,
                   isExplaining: viewModel.isExplaining, onSkipExplanation: viewModel.skipExplanation)
    }

    private var countingSheet: some View {
        WorkoutSheet(feedback: viewModel.feedback,
                     repsDone: viewModel.repsDone,
                     repsTarget: viewModel.repsTarget,
                     repsLabel: viewModel.repsLabel,
                     onCountManually: viewModel.countRep,
                     onRestart: viewModel.restartSet,
                     onPause: viewModel.pause,
                     onSkip: viewModel.skipExercise)
    }

    /// Keeps a sheet at the bottom of the camera. It scrolls only when very large text does not fit.
    private func overCamera(@ViewBuilder _ sheet: () -> some View) -> some View {
        ViewThatFits(in: .vertical) {
            sheet()
            ScrollView { sheet() }
        }
        .frame(maxHeight: .infinity, alignment: .bottom)
        .padding(8)
    }

    /// Tells VoiceOver users what changed, because the screen changes on its own.
    private func announce() {
        guard let text = viewModel.announcement else { return }
        var message = AttributedString(text.spokenNames)     // تعديل: أسماء التمارين تنقال بالإنقليزي
        message.accessibilitySpeechAnnouncementPriority = viewModel.isAnnouncementUrgent ? .high : .low
        AccessibilityNotification.Announcement(message).post()
    }

    private func phaseChanged() {
        switch scenePhase {
        case .background: viewModel.appWentToBackground()
        case .active: checkCamera()
        default: break
        }
    }

    /// Runs again after the permission question, and after coming back from Settings.
    private func checkCamera() { viewModel.cameraAccessChanged(isDenied: CameraAccess.isDenied) }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }

    /// Asks first, unless there is nothing to lose.
    private func closeTapped() {
        if viewModel.hasProgress {
            viewModel.close()
        } else {
            onLeave()
        }
    }

    /// VoiceOver's "Z". A result on the screen has nothing to ask about.
    private func goBack() {
        if viewModel.state == .summary {
            onFinish()
        } else if viewModel.isEndedEarly {
            onLeave()
        } else {
            closeTapped()
        }
    }

    /// Shows what is saved first. With no rep counted there is nothing to show, so it goes straight to Home.
    private func endWorkout() {
        if viewModel.hasResults {
            viewModel.endEarly()
        } else {
            viewModel.dismissEndConfirm()
            onLeave()
        }
    }

    private func closeIfNothingWasDone() {
        if viewModel.isFinishedWithoutReps { onFinish() }
    }
}

#Preview("الشرح") { TrainingView(viewModel: .preview(.learning)).appEnvironment() }
#Preview("التوجيه") { TrainingView(viewModel: .preview(.positioning)).appEnvironment() }
#Preview("يعدّ") { TrainingView(viewModel: .preview(.counting)).appEnvironment() }
#Preview("احتُسبت") { TrainingView(viewModel: .preview(.counted)).appEnvironment() }
#Preview("خطأ") { TrainingView(viewModel: .preview(.wrong)).appEnvironment() }
#Preview("لم أرها") { TrainingView(viewModel: .preview(.unsure)).appEnvironment() }
#Preview("خارج الإطار") { TrainingView(viewModel: .preview(.lostFrame)).appEnvironment() }
#Preview("متوقف") { TrainingView(viewModel: .preview(.paused)).appEnvironment() }
#Preview("راحة") { TrainingView(viewModel: .preview(.resting)).appEnvironment() }
#Preview("راحة قبل تمرين جديد") { TrainingView(viewModel: .lastSetPreview).appEnvironment() }
#Preview("تخطّيت") { TrainingView(viewModel: .preview(.skipped)).appEnvironment() }
#Preview("الملخص") { TrainingView(viewModel: .preview(.summary)).appEnvironment() }
#Preview("خط كبير جدًا") {
    TrainingView(viewModel: .preview(.counting)).appEnvironment().dynamicTypeSize(.accessibility3)
}
