//
//  WatchContentView.swift  (watchOS)
//  Root view: shows the screen chosen by WatchWorkoutViewModel.
//  The screens themselves live in Views/Screens.
//

import SwiftUI

struct WatchContentView: View {
    @StateObject private var viewModel = WatchWorkoutViewModel()

    var body: some View {
        NavigationStack {
            currentScreen
                .padding(.horizontal, 4)
                .containerBackground(viewModel.background, for: .navigation)
                .toolbar(.hidden, for: .navigationBar)
        }
        .environment(\.layoutDirection, Locale.appIsArabic ? .rightToLeft : .leftToRight)
        .writingDirection(strategy: .layoutBased)
        .animation(.easeInOut(duration: 0.2), value: viewModel.screen.id)
        .onAppear(perform: viewModel.onAppear)
    }

    @ViewBuilder
    private var currentScreen: some View {
        let snapshot = viewModel.snapshot
        switch viewModel.screen {
        case .phoneFar:
            PhoneFarScreen(onDismiss: viewModel.dismissPhoneFar)
        case .correction(let correction):
            CorrectionScreen(correction: correction, snapshot: snapshot)
        case .ready:
            ReadyScreen(snapshot: snapshot, onStart: viewModel.start, onSkip: viewModel.skipExercise)
        case .counting:
            CountingScreen(snapshot: snapshot, heartRate: viewModel.heartRate, onPause: viewModel.pause)
        case .rest:
            RestScreen(snapshot: snapshot, onSkip: viewModel.skipRest)
        case .paused:
            PausedScreen(snapshot: snapshot, onResume: viewModel.resume, onSkip: viewModel.skipExercise,
                         onEnd: viewModel.end)
        case .done:
            DoneScreen(snapshot: snapshot, onFinish: viewModel.finish)
        case .lesson(let playing):
            LessonScreen(playing: playing)
        }
    }
}

#Preview {
    WatchContentView()
}
