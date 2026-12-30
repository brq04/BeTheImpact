import SwiftUI

/// Step 1 of "create your plan": the user picks the exercises.
struct ExerciseSelectionView: View {
    @State var draft: PlanDraft
    let onSave: (PlanDraft) -> Void
    let onDelete: (() -> Void)?             // nil while the plan is new
    @State private var isOrderPresented = false

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(TrainingExercise.all) { exercise in
                    card(exercise)
                }
            }
            .padding()
        }
        .navigationTitle("اختر تمارينك")
        .bottomButtonBar { nextButton }
        .toolbar(.hidden, for: .tabBar)
        .navigationDestination(isPresented: $isOrderPresented) {
            PlanOrderView(draft: $draft, onSave: onSave, onDelete: onDelete)
        }
    }

    @ViewBuilder
    private var nextButton: some View {
        if draft.exerciseIDs.isEmpty {
            AppButton(title: "اختر تمرينًا واحدًا على الأقل", kind: .secondary, action: {})
                .disabled(true)
        } else {
            AppButton(verbatim: String(localized: "التالي: \(draft.exerciseIDs.count.counted(.exercise))")) {
                isOrderPresented = true
            }
        }
    }

    private func card(_ exercise: TrainingExercise) -> some View {
        let isSelected = draft.exerciseIDs.contains(exercise.id)
        return Button { toggle(exercise) } label: {
            VStack(alignment: .leading, spacing: 8) {
                ExerciseThumbnail(picture: exercise.picture)
                    .frame(height: 120)
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: isSelected ? "checkmark.circle.fill" : "plus.circle")
                            .font(.title2)
                            .foregroundStyle(isSelected ? Color.brand : .white)
                            .padding(8)
                    }
                Text(exercise.name)
                    .font(.headline)
                Text(exercise.summary)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text(exercise.needsDumbbells ? "يحتاج وزن" : "بدون أدوات")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .background(Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: .cardCorner).strokeBorder(Color.brand, lineWidth: 2)
                }
            }
        }
        .buttonStyle(.plain)
        .spokenLabel(String(localized: "\(exercise.name)، \(exercise.summary)"))  // تعديل: أسماء التمارين تنقال بالإنقليزي
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func toggle(_ exercise: TrainingExercise) {
        if let index = draft.exerciseIDs.firstIndex(of: exercise.id) {
            draft.exerciseIDs.remove(at: index)
        } else {
            draft.exerciseIDs.append(exercise.id)
        }
    }
}

#Preview {
    NavigationStack {
        ExerciseSelectionView(draft: PlanDraft(planID: nil, name: "", exerciseIDs: ["squat", "push_up"]),
                              onSave: { _ in }, onDelete: nil)
    }
    .appEnvironment()
}
