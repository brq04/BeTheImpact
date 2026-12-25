import SwiftUI

/// The user picks one of the ready plans.
struct PlanPickerView: View {
    let current: TrainingPlan?
    let hasUnfinishedWorkout: Bool      // changing the plan would drop it
    let onSave: (TrainingPlan) -> Void

    @State private var selection: TrainingPlan
    @State private var isChangeConfirmPresented = false

    init(current: TrainingPlan? = nil, hasUnfinishedWorkout: Bool = false, onSave: @escaping (TrainingPlan) -> Void) {
        self.current = current
        self.hasUnfinishedWorkout = hasUnfinishedWorkout
        _selection = State(initialValue: current ?? .fullBody)
        self.onSave = onSave
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("ابدأ بخطة جاهزة، ويمكنك تغييرها في أي وقت.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 8)

                ForEach(TrainingPlan.allCases) { plan in
                    PlanOption(plan: plan, isSelected: selection == plan) { selection = plan }
                }
            }
            .padding()
        }
        .navigationTitle("اختر خطتك")
        .safeAreaInset(edge: .bottom) {
            AppButton(title: "احفظ خطتي", action: saveTapped)
                .padding()
        }
        .alert("تغيير الخطة؟", isPresented: $isChangeConfirmPresented) {
            Button("أبقِ خطتي", role: .cancel) {}
            Button("غيّر الخطة", role: .destructive) { onSave(selection) }
        } message: {
            Text("لديك تمرين لم تكمله. إذا غيّرت الخطة، يُحذف ولا يمكنك متابعته.")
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
struct PlanOption: View {
    let plan: TrainingPlan
    let isSelected: Bool
    let action: () -> Void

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
        .accessibilityLabel("\(plan.title)، \(plan.equipment)، \(plan.exercisesText)")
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
        }
    }

    /// Three pictures side by side. Only the names when the text is too large for them.
    @ViewBuilder
    private var exercises: some View {
        if dynamicTypeSize.isAccessibilitySize {
            Text(plan.exercisesText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.leading)
        } else {
            HStack(alignment: .top, spacing: 10) {
                ForEach(plan.exercises) { exercise in
                    VStack(spacing: 6) {
                        ExerciseThumbnail(picture: exercise.picture)
                            .frame(height: 84)
                        Text(exercise.name)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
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
