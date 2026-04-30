//
//  WorkoutBuilderView.swift
//  PULSE
//
//  Drag-to-arrange custom workout. Add exercises from library, set sets/reps.
//

import SwiftUI

struct WorkoutBuilderView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.pulseAccent) private var accent

    @State private var title: String = "Push · Custom"
    @State private var blocks: [WorkoutBlock] = [
        WorkoutBlock(exercise: MockData.exercises[0],
                     sets: Array(repeating: WorkoutSet(targetWeightKg: 80, targetReps: 8), count: 4)),
        WorkoutBlock(exercise: MockData.exercises[4],
                     sets: Array(repeating: WorkoutSet(targetWeightKg: 50, targetReps: 8), count: 3)),
    ]
    @State private var presentingPicker = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl2) {
                titleField
                summaryRow
                blocksList
                addExercise
                actions
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Build workout")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $presentingPicker) {
            ExercisePickerSheet { exercise in
                blocks.append(WorkoutBlock(exercise: exercise,
                                            sets: Array(repeating: WorkoutSet(targetWeightKg: 0, targetReps: 8), count: 3)))
                presentingPicker = false
            }
        }
    }

    private var titleField: some View {
        TextField("Workout name", text: $title)
            .font(.system(size: 24, weight: .semibold))
            .foregroundStyle(PulseColor.text)
            .padding(.bottom, PulseSpacing.sm)
            .overlay(alignment: .bottom) {
                Rectangle().fill(PulseColor.border).frame(height: 1)
            }
    }

    private var summaryRow: some View {
        HStack(spacing: PulseSpacing.l) {
            stat(label: "LIFTS", value: "\(blocks.count)")
            stat(label: "SETS", value: "\(blocks.reduce(0) { $0 + $1.sets.count })")
            stat(label: "EST. TIME", value: "\(blocks.count * 8) min")
        }
    }

    private func stat(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            MicroLabel(label)
            Text(value)
                .font(.system(size: 18, weight: .semibold, design: .monospaced))
                .foregroundStyle(PulseColor.text)
        }
    }

    private var blocksList: some View {
        VStack(spacing: PulseSpacing.s) {
            ForEach(blocks.indices, id: \.self) { idx in
                blockCard(blocks[idx], at: idx)
            }
        }
    }

    private func blockCard(_ block: WorkoutBlock, at index: Int) -> some View {
        HStack(spacing: PulseSpacing.l) {
            CatalogImage(block.exercise.appImage)
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 2) {
                Text(block.exercise.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(PulseColor.text)
                Text("\(block.sets.count) sets · \(block.sets.first?.targetReps ?? 0) reps")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(PulseColor.text2)
            }
            Spacer()
            Button { blocks.remove(at: index) } label: {
                Image(systemName: "minus.circle.fill")
                    .foregroundStyle(PulseColor.error)
            }
            Image(systemName: "line.3.horizontal")
                .foregroundStyle(PulseColor.text3)
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var addExercise: some View {
        Button { presentingPicker = true } label: {
            HStack {
                Image(systemName: "plus")
                Text("Add exercise")
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .foregroundStyle(accent.color)
    }

    private var actions: some View {
        VStack(spacing: PulseSpacing.s) {
            PrimaryButton(title: "Save workout") { dismiss() }
            GhostButton(title: "Cancel") { dismiss() }
        }
    }
}

private struct ExercisePickerSheet: View {
    var onPick: (Exercise) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(MockData.exercises) { ex in
                Button {
                    onPick(ex)
                } label: {
                    HStack {
                        CatalogImage(ex.appImage)
                            .frame(width: 40, height: 40)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        VStack(alignment: .leading) {
                            Text(ex.name).foregroundStyle(PulseColor.text)
                            Text(ex.primaryMuscle.label)
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(PulseColor.text3)
                        }
                    }
                }
            }
            .navigationTitle("Add exercise")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
