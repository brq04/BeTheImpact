import SwiftUI

struct WorkoutView: View {
    @State var viewModel: WorkoutViewModel
    var onExit: () -> Void = {}

    var body: some View {
        NavigationStack {
            ZStack {
                CameraPlaceholder()
                content
            }
            .navigationTitle(viewModel.screenTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if viewModel.showsCloseButton {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("إغلاق", systemImage: "xmark", action: viewModel.close)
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
            // VoiceOver: two-finger double tap pauses and resumes.
            .accessibilityAction(.magicTap, viewModel.togglePause)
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
                     nextText: viewModel.nextSetText,
                     onNext: viewModel.startNextSet, onRestart: viewModel.restartSet)
                .background(.black)
                .task { await viewModel.runRestTimer() }
        case .skipped:
            SkippedView(plan: viewModel.plan, continueTitle: viewModel.continueTitle,
                        onReturn: viewModel.returnToSkipped, onContinue: viewModel.continueAfterSkip)
                .background(.black)
        case .summary:
            SummaryView(summary: viewModel.summary, headline: viewModel.summaryHeadline,
                        title: viewModel.summaryTitle, detail: viewModel.summaryDetail,
                        selectedFeeling: viewModel.feeling,
                        onSelectFeeling: { viewModel.feeling = $0 },
                        onDone: onExit)
                .background(.black)
        }
    }

    private var counting: some View {
        VStack {
            WorkoutBanner(text: viewModel.feedback.bannerText,
                          symbol: viewModel.feedback.bannerSymbol,
                          tone: viewModel.feedback.tone)
            Spacer()
            WorkoutSheet(feedback: viewModel.feedback,
                         repsDone: viewModel.repsDone,
                         repsTarget: viewModel.repsTarget,
                         repsLabel: viewModel.repsLabel,
                         onCountManually: viewModel.countManually,
                         onRestart: viewModel.restartSet,
                         onPause: viewModel.pause,
                         onSkip: viewModel.skipExercise)
        }
        .padding(8)
    }

    private func endWorkout() {
        viewModel.dismissEndConfirm()
        onExit()
    }
}

/// Stands in for the live camera until the detection code is connected.
private struct CameraPlaceholder: View {
    var body: some View {
        ZStack {
            Color.black
            Image(systemName: "figure.strengthtraining.functional")
                .font(.largeTitle)
                .imageScale(.large)
                .foregroundStyle(.quaternary)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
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
