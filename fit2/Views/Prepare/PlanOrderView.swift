import SwiftUI

/// Step 2 of "create your plan": the name, the order, and delete for a plan that exists.
struct PlanOrderView: View {
    @Binding var draft: PlanDraft
    let onSave: (PlanDraft) -> Void
    let onDelete: (() -> Void)?             // nil while the plan is new
    @State private var isDeleteConfirmPresented = false

    private var exercises: [TrainingExercise] { draft.exerciseIDs.compactMap(TrainingExercise.with(id:)) }

    private var displayName: String {
        let trimmed = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? String(localized: "خطتي") : trimmed
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                nameField
                header
                ForEach(Array(exercises.enumerated()), id: \.element.id) { index, exercise in
                    row(exercise, at: index)
                }
            }
            .padding()
        }
        .navigationTitle("رتّب خطتك")
        .toolbar {
            if onDelete != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .destructive) { isDeleteConfirmPresented = true } label: {
                        Image(systemName: "trash")
                    }
                    .accessibilityLabel("احذف الخطة")
                }
            }
        }
        .bottomButtonBar {
            AppButton(title: "احفظ خطتي") { onSave(draft) }
        }
        .toolbar(.hidden, for: .tabBar)
        .alert("تحذف «\(displayName)»؟", isPresented: $isDeleteConfirmPresented) {
            Button("إلغاء، أبقِ الخطة", role: .cancel) {}
            Button("احذف الخطة", role: .destructive) { onDelete?() }
        } message: {
            Text("لن تقدر على استرجاعها. التمارين نفسها تبقى في التطبيق.")
        }
        .onChange(of: draft.name) {
            if draft.name.count > 30 { draft.name = String(draft.name.prefix(30)) }
        }
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("اسم الخطة")
                .font(.footnote)
                .foregroundStyle(.secondary)
            TextField("خطتي", text: $draft.name)
                .font(.title3.weight(.semibold))
                .padding()
                .overlay {
                    RoundedRectangle(cornerRadius: .smallCorner).strokeBorder(.white.opacity(0.3))
                }
        }
    }

    private var header: some View {
        let equipment = exercises.contains(where: \.needsDumbbells)
            ? String(localized: "تحتاج وزن") : String(localized: "بدون أدوات")
        return AdaptiveStack {
            Text("ترتيب التمارين")
                .font(.title3.weight(.bold))
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(String(localized: "\(exercises.count.counted(.exercise))، \(equipment)"))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private func row(_ exercise: TrainingExercise, at index: Int) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                ExerciseThumbnail(picture: exercise.picture)
                    .frame(width: 72, height: 56)
                VStack(alignment: .leading, spacing: 2) {
                    Text(exercise.name)
                        .font(.headline)
                        .spokenLabel(exercise.name)  // تعديل: أسماء التمارين تنقال بالإنقليزي
                    Text("رقم \(index + 1) من \(exercises.count)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 8) {
                Button { move(index, by: -1) } label: { Label("للأعلى", systemImage: "arrow.up") }
                    .disabled(index == 0)
                    .spokenLabel(String(localized: "حرّك \(exercise.name) للأعلى"))
                Button { move(index, by: 1) } label: { Label("للأسفل", systemImage: "arrow.down") }
                    .disabled(index == exercises.count - 1)
                    .spokenLabel(String(localized: "حرّك \(exercise.name) للأسفل"))
                Spacer(minLength: 0)
                Button("احذف", role: .destructive) { remove(exercise) }
                    .disabled(exercises.count == 1)     // a plan keeps at least one exercise
                    .spokenLabel(String(localized: "احذف \(exercise.name) من الخطة"))
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
        }
        .padding()
        .background(Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
    }

    private func move(_ index: Int, by offset: Int) {
        let target = index + offset
        guard draft.exerciseIDs.indices.contains(target) else { return }
        withAnimation { draft.exerciseIDs.swapAt(index, target) }
    }

    private func remove(_ exercise: TrainingExercise) {
        withAnimation { draft.exerciseIDs.removeAll { $0 == exercise.id } }
    }
}

#Preview("خطة جديدة") {
    @Previewable @State var draft = PlanDraft(planID: nil, name: "خطتي", exerciseIDs: ["squat", "dumbbell_row", "shoulder_press"])
    return NavigationStack {
        PlanOrderView(draft: $draft, onSave: { _ in }, onDelete: nil)
    }
    .appEnvironment()
}

#Preview("تعديل خطة") {
    @Previewable @State var draft = PlanDraft(planID: "x", name: "خطتي", exerciseIDs: ["squat", "dumbbell_row"])
    return NavigationStack {
        PlanOrderView(draft: $draft, onSave: { _ in }, onDelete: {})
    }
    .appEnvironment()
}
