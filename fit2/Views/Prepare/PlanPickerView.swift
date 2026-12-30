import SwiftUI

/// What the user is making in the two screens of "create your plan".
struct PlanDraft: Identifiable, Hashable {
    let id = UUID()
    var planID: String?             // nil while it is a new plan
    var name: String
    var exerciseIDs: [String]
    var amounts: [String: ExerciseAmount] = [:]     // by exercise id

    /// What the plan asks for now: the user's choice, or the exercise's own.
    func amount(of exercise: TrainingExercise) -> ExerciseAmount { amounts[exercise.id] ?? exercise.amount }
}

/// The user picks a plan: a ready one, or one they made.
struct PlanPickerView: View {
    let store: DataStore
    let onSave: (TrainingPlan) -> Void

    @State private var selection: TrainingPlan
    @State private var draft: PlanDraft?
    @State private var isChangeConfirmPresented = false

    /// `selection` is the plan the user already tapped on Home.
    init(store: DataStore, selection: TrainingPlan? = nil, onSave: @escaping (TrainingPlan) -> Void) {
        self.store = store
        self.onSave = onSave
        _selection = State(initialValue: selection ?? store.currentPlan ?? .fullBody)
    }

    private var plans: [TrainingPlan] { TrainingPlan.choices + store.customPlans.map(\.plan) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("ابدأ بخطة جاهزة، ويمكنك تغييرها في أي وقت.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 8)

                // First, so it shows without scrolling and VoiceOver reaches it right after the title
                createCard

                ForEach(plans) { plan in
                    PlanOption(plan: plan, isSelected: selection == plan,
                               action: { selection = plan },
                               onEdit: plan.isCustom ? { edit(plan) } : nil)
                }
            }
            .padding()
        }
        .navigationTitle("اختر خطتك")
        .bottomButtonBar {
            AppButton(title: "اعتمد هذه الخطة", action: saveTapped)
        }
        .navigationDestination(item: $draft) { draft in
            ExerciseSelectionView(draft: draft, onSave: saveDraft, onDelete: deleteAction(for: draft))
        }
        .alert("تغيير الخطة؟", isPresented: $isChangeConfirmPresented) {
            Button("أبقِ خطتي", role: .cancel) {}
            Button("غيّر الخطة", role: .destructive) { onSave(selection) }
        } message: {
            Text("لديك تمرين لم تكمله. إذا غيّرت الخطة، يُحذف ولا يمكنك متابعته.")
        }
    }

    /// The dashed card that starts a plan of the user's own.
    private var createCard: some View {
        Button { draft = PlanDraft(planID: nil, name: "", exerciseIDs: []) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("أنشئ خطتك")
                        .font(.title3.weight(.bold))
                    Text("اختر التمارين والترتيب بنفسك")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "plus")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.black)
                    .frame(width: 44, height: 44)
                    .background(Color.brand, in: .circle)
                    .accessibilityHidden(true)
            }
            .padding()
            .overlay {
                RoundedRectangle(cornerRadius: .cardCorner)
                    .strokeBorder(.white.opacity(0.3), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private func edit(_ plan: TrainingPlan) {
        draft = PlanDraft(planID: plan.id, name: plan.title, exerciseIDs: plan.exercises.map(\.id),
                          amounts: Dictionary(uniqueKeysWithValues: plan.exercises.map { ($0.id, $0.amount) }))
    }

    private func saveDraft(_ draft: PlanDraft) {
        selection = store.saveCustomPlan(id: draft.planID, name: draft.name, exerciseIDs: draft.exerciseIDs,
                                      amounts: draft.amounts)
        self.draft = nil                    // back to the list, with the new plan selected
    }

    /// Only a plan that already exists can be deleted.
    private func deleteAction(for draft: PlanDraft) -> (() -> Void)? {
        guard let id = draft.planID else { return nil }
        return {
            store.deleteCustomPlan(id: id)
            if selection.id == id { selection = store.currentPlan ?? .fullBody }
            self.draft = nil
        }
    }

    private func saveTapped() {
        if store.unfinishedSession != nil && selection != store.currentPlan {
            isChangeConfirmPresented = true
        } else {
            onSave(selection)
        }
    }
}

/// One plan, with a picture of each exercise. The whole card is the button.
/// A plan the user made also has a pencil to change it.
struct PlanOption: View {
    let plan: TrainingPlan
    let isSelected: Bool
    let action: () -> Void
    var onEdit: (() -> Void)? = nil

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                header
                exercises
            }
            .padding()
            .background(Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: .cardCorner).strokeBorder(Color.brand, lineWidth: 2)
                }
            }
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            if let onEdit {
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .font(.subheadline.weight(.bold))
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.1), in: .circle)
                }
                .buttonStyle(.plain)
                .padding(10)
                .accessibilityLabel("عدّل «\(plan.title)»")
            }
        }
        .accessibilityElement(children: .contain)
        .spokenLabel(String(localized: "\(plan.title)، \(plan.equipment)، \(plan.exercisesText)"))  // تعديل: أسماء التمارين تنقال بالإنقليزي
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.title2)
                .foregroundStyle(isSelected ? Color.brand : Color.white.opacity(0.4))

            AdaptiveStack {
                Text(plan.title)
                    .font(.title3.weight(.bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(plan.equipment)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(.trailing, onEdit == nil ? 0 : 40)     // room for the pencil
        }
    }

    /// Three pictures side by side. Only the names when the text is too large for them.
    @ViewBuilder
    private var exercises: some View {
        if dynamicTypeSize.isAccessibilitySize {
            Text(plan.exercisesText)
                .font(.subheadline)
                .spokenLabel(plan.exercisesText)  // تعديل: أسماء التمارين تنقال بالإنقليزي
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.leading)
        } else {
            HStack(alignment: .top, spacing: 10) {
                ForEach(plan.exercises.prefix(3)) { exercise in
                    VStack(spacing: 6) {
                        ExerciseThumbnail(picture: exercise.picture)
                            .frame(height: 84)
                        Text(exercise.name)
                            .font(.footnote.weight(.semibold))
                            .spokenLabel(exercise.name)  // تعديل: أسماء التمارين تنقال بالإنقليزي
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            if plan.exercises.count > 3 {
                Text("+\(plan.exercises.count - 3)")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    NavigationStack { PlanPickerView(store: .emptyPreview, onSave: { _ in }) }
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    NavigationStack { PlanPickerView(store: .emptyPreview, onSave: { _ in }) }
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}

#Preview("بطاقة خطة") {
    VStack {
        PlanOption(plan: .fullBody, isSelected: true, action: {})
        PlanOption(plan: .lowerBody, isSelected: false, action: {})
        PlanOption(plan: .custom(id: "preview", name: "خطتي", exercises: [.squat, .row, .shoulderPress, .pushUp]),
                   isSelected: false, action: {}, onEdit: {})
    }
    .padding()
    .appEnvironment()
}
