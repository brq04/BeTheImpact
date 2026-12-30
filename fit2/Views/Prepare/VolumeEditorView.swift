import SwiftUI

/// Sets and reps of one exercise. Steppers, so VoiceOver can raise and lower the number.
struct VolumeEditorView: View {
    let exercise: PlanExercise
    let onSave: (Int, Int) -> Void
    let onReset: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var sets: Int
    @State private var reps: Int

    init(exercise: PlanExercise, onSave: @escaping (Int, Int) -> Void, onReset: @escaping () -> Void) {
        self.exercise = exercise
        self.onSave = onSave
        self.onReset = onReset
        _sets = State(initialValue: exercise.sets)
        _reps = State(initialValue: exercise.reps)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(value: $sets, in: ExerciseVolume.sets) {
                        Text("المجموعات: \(sets.arabic)")
                    }
                    Stepper(value: $reps, in: ExerciseVolume.reps) {
                        Text("العدّات في كل مجموعة: \(reps.arabic)")
                    }
                }
                Section {
                    Button("ارجع إلى الأرقام الأصلية") {
                        onReset()
                        dismiss()
                    }
                }
            }
            .navigationTitle(exercise.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("إلغاء") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("حفظ") {
                        onSave(sets, reps)
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
        .preferredColorScheme(.dark)
    }
}
