import SwiftUI

/// The user picks one of the ready plans, then saves.
struct PlanPickerView: View {
    let current: TrainingPlan?          // the plan the user has now
    let hasUnfinishedWorkout: Bool      // changing the plan would drop it
    let onSave: (TrainingPlan) -> Void

    @State private var selection: TrainingPlan
    @State private var isChangeConfirmPresented = false

    init(current: TrainingPlan? = nil, selection: TrainingPlan = .fullBody, hasUnfinishedWorkout: Bool = false,
         onSave: @escaping (TrainingPlan) -> Void) {
        self.current = current
        self.hasUnfinishedWorkout = hasUnfinishedWorkout
        _selection = State(initialValue: current ?? selection)
        self.onSave = onSave
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(TrainingPlan.choices) { plan in
                    PlanOption(plan: plan, isSelected: selection == plan, isCurrent: current == plan) { selection = plan }
                }
            }
            .padding()
        }
        .navigationTitle("اختر خطتك")
        .navigationBarTitleDisplayMode(.large)
        .safeAreaInset(edge: .bottom) {
            AppButton(title: "احفظ الخطة", action: saveTapped)
                .padding()
        }
        .alert("تغيير الخطة؟", isPresented: $isChangeConfirmPresented) {
            Button("إلغاء", role: .cancel) {}
            Button("غيّر الخطة") { onSave(selection) }
        } message: {
            Text("لم تكمل تمرين اليوم. إذا غيّرت الخطة، فلن تستطيع متابعته.")
        }
    }

    private func saveTapped() {
        if hasUnfinishedWorkout && selection != current {
            isChangeConfirmPresented = true
        } else {
            onSave(selection)
        }
    }
}

/// One ready plan, with a picture of each exercise. The whole card is the button.
/// The selected one is white with a check mark, so it is clear without seeing colours.
struct PlanOption: View {
    let plan: TrainingPlan
    let isSelected: Bool
    var isCurrent = false
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                header
                exercises
            }
            .padding()
            .foregroundStyle(isSelected ? .black : .white)
            .background(isSelected ? Color.white : Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(spokenText)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var spokenText: String {
        let tag = isCurrent ? String(localized: "خطتك الآن") : plan.equipment
        return [plan.title, tag, plan.exercisesText].joined(separator: ". ")
    }

    /// The smaller words, dark enough on white and light enough on black.
    private var softColor: Color { isSelected ? Color.black.opacity(0.75) : Color.white.opacity(0.7) }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.title2)
                .foregroundStyle(isSelected ? Color.black : Color.white.opacity(0.55))

            AdaptiveStack {
                Text(plan.title)
                    .font(.title3.weight(.bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                if isCurrent {
                    Text("خطتك الآن")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(isSelected ? softColor : Color(.softCream))
                } else {
                    Text(plan.equipment)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(softColor)
                }
            }
        }
    }

    /// Three pictures side by side. Only the names when the text is too large for them.
    @ViewBuilder
    private var exercises: some View {
        if dynamicTypeSize.isAccessibilitySize {
            Text(plan.exercisesText)
                .font(.subheadline)
                .foregroundStyle(softColor)
                .multilineTextAlignment(.leading)
        } else {
            HStack(alignment: .top, spacing: 8) {
                ForEach(plan.exercises) { exercise in
                    VStack(spacing: 6) {
                        ExerciseThumbnail(picture: exercise.picture)
                            .frame(height: 72)
                        Text(exercise.name)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(softColor)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { PlanPickerView(onSave: { _ in }) }
        .appEnvironment()
}

#Preview("يغيّر خطته") {
    NavigationStack { PlanPickerView(current: .lowerBody, onSave: { _ in }) }
        .appEnvironment()
}

#Preview("خط كبير جدًا") {
    NavigationStack { PlanPickerView(onSave: { _ in }) }
        .appEnvironment()
        .dynamicTypeSize(.accessibility3)
}

#Preview("بطاقة خطة") {
    VStack {
        PlanOption(plan: .fullBody, isSelected: true, action: {})
        PlanOption(plan: .lowerBody, isSelected: false, action: {})
    }
    .padding()
    .appEnvironment()
}
