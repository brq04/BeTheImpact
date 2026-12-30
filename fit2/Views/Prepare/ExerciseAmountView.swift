import SwiftUI

/// Changes the sets and the reps of one exercise in the plan being made.
struct ExerciseAmountView: View {
    let exercise: TrainingExercise
    @Binding var draft: PlanDraft
    @Environment(\.dismiss) private var dismiss

    /// What the user chose. It reaches the draft when they tap "تم", or "طبّقها على كل التمارين".
    @State private var amount: ExerciseAmount

    init(exercise: TrainingExercise, draft: Binding<PlanDraft>) {
        self.exercise = exercise
        _draft = draft
        _amount = State(initialValue: draft.wrappedValue.amount(of: exercise))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ExerciseThumbnail(picture: exercise.picture)
                        .frame(width: 190, height: 140)
                    stepper(title: "عدد المجموعات", value: $amount.sets, range: ExerciseAmount.setsRange,
                            unit: amount.sets.word(.set), noun: .set)
                    stepper(title: "العدّات في كل مجموعة", value: $amount.reps, range: ExerciseAmount.repsRange,
                            unit: amount.reps.word(.rep), noun: .rep)
                    if draft.exerciseIDs.count > 1 {
                        AppButton(title: "طبّقها على كل التمارين", kind: .secondary) {
                            for id in draft.exerciseIDs { draft.amounts[id] = amount }
                            dismiss()
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(exercise.name)
            .navigationBarTitleDisplayMode(.inline)
            .bottomButtonBar {
                AppButton(title: "تم") {
                    draft.amounts[exercise.id] = amount
                    dismiss()
                }
            }
        }
        .presentationDetents([.large])
    }

    /// A card with the number in the middle and a − and a + on its sides.
    private func stepper(title: LocalizedStringKey, value: Binding<Int>, range: ClosedRange<Int>,
                         unit: String, noun: CountedNoun) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.headline)
            HStack {
                roundButton("minus", label: "أنقص", isDisabled: value.wrappedValue <= range.lowerBound) {
                    value.wrappedValue -= 1
                }
                VStack(spacing: 2) {
                    Text(value.wrappedValue.arabic)
                        .font(.system(size: 56, weight: .bold))
                        .contentTransition(.numericText())
                    Text(unit)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                roundButton("plus", label: "زد", isDisabled: value.wrappedValue >= range.upperBound) {
                    value.wrappedValue += 1
                }
            }
        }
        .padding()
        .background(Color(.cardBackground), in: .rect(cornerRadius: .cardCorner))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(value.wrappedValue.counted(noun))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: value.wrappedValue = min(value.wrappedValue + 1, range.upperBound)
            case .decrement: value.wrappedValue = max(value.wrappedValue - 1, range.lowerBound)
            @unknown default: break
            }
        }
    }

    private func roundButton(_ symbol: String, label: LocalizedStringKey, isDisabled: Bool,
                             action: @escaping () -> Void) -> some View {
        Button { withAnimation { action() } } label: {
            Image(systemName: symbol)
                .font(.title2.weight(.bold))
                .frame(width: 60, height: 60)
                .background(Color(.secondaryFill), in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.4 : 1)
    }
}

#Preview {
    @Previewable @State var draft = PlanDraft(planID: nil, name: "خطتي", exerciseIDs: ["squat", "push_up"])
    return ExerciseAmountView(exercise: .squat, draft: $draft)
        .appEnvironment()
}
