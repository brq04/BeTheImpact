//
//  WorkoutView.swift
//  Main camera screen: live camera + skeleton, debug HUD, session controls and exercise picker.
//

import SwiftUI

struct WorkoutView: View {
    @StateObject private var viewModel = WorkoutViewModel()

    var body: some View {
        ZStack {
            Color.black

            if let image = viewModel.frameImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            }

            PoseOverlay(joints: viewModel.joints, videoAspect: viewModel.videoAspect)
        }
        .overlay(alignment: .topLeading) {
            DebugHUDView(camera: viewModel.camera)
        }
        .overlay(alignment: .bottom) {
            VStack(spacing: 12) {
                SessionControlsView(
                    status: viewModel.statusText,
                    actions: viewModel.actions,
                    onAction: viewModel.perform
                )
                ExercisePickerView(selection: $viewModel.selectedExercise)
            }
            .padding(.bottom, 40)
        }
        .ignoresSafeArea()
        .onAppear(perform: viewModel.onAppear)
    }
}
