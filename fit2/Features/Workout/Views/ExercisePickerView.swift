//
//  ExercisePickerView.swift
//  Menu for choosing which exercise the camera analyzes.
//

import SwiftUI

struct ExercisePickerView: View {
    @Binding var selection: Exercise

    var body: some View {
        Picker("Exercise", selection: $selection) {
            ForEach(Exercise.allCases) { Text($0.rawValue).tag($0) }
        }
        .pickerStyle(.menu)
        .tint(.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.black.opacity(0.6), in: Capsule())
    }
}

#Preview {
    @Previewable @State var exercise: Exercise = .squat
    ExercisePickerView(selection: $exercise)
        .padding()
        .background(.gray)
}
