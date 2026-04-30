//
//  WorkoutCompletionView.swift
//  PULSE
//
//  Post-workout celebration. Hero stat, metric grid, PRs hit, share.
//

import SwiftUI

struct WorkoutCompletionView: View {

    let completion: WorkoutCompletion
    var onDone: () -> Void = {}
    @Environment(\.pulseAccent) private var accent

    var body: some View {
        ScrollView {
            VStack(spacing: PulseSpacing.xl3) {
                hero
                    .padding(.top, PulseSpacing.xl4)
                statsGrid
                if !completion.prsHit.isEmpty { prCard }
                actions
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.bottom, 120)
        }
        .background(
            ZStack {
                PulseColor.bg
                LinearGradient(
                    colors: [accent.color.opacity(0.15), .clear],
                    startPoint: .top, endPoint: .center
                )
            }
            .ignoresSafeArea()
        )
        .navigationBarBackButtonHidden(true)
    }

    private var hero: some View {
        VStack(spacing: PulseSpacing.m) {
            AISignature(state: .insight, size: 72)
                .padding(.bottom, PulseSpacing.s)
            MicroLabel("Session complete")
            Text(completion.workoutTitle)
                .font(PulseFont.title1)
                .tracking(PulseTracking.display(forSize: 30))
                .foregroundStyle(PulseColor.text)
            CountUpNumber(target: Double(completion.durationSeconds), size: 80, color: accent.color) { v in
                let m = Int(v) / 60
                let s = Int(v) % 60
                return String(format: "%d:%02d", m, s)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            statCell(label: "Volume", value: "\(Int(completion.totalVolumeKg).formatted())", unit: "kg")
            statCell(label: "Sets", value: "\(completion.totalSets)", unit: nil)
            statCell(label: "Reps", value: "\(completion.totalReps)", unit: nil)
            statCell(label: "Avg HR", value: "\(completion.avgHRBpm)", unit: "bpm")
            statCell(label: "Calories", value: "\(completion.calories)", unit: "kcal")
            statCell(label: "Avg RPE", value: String(format: "%.1f", completion.avgRPE), unit: nil)
        }
    }

    private func statCell(label: String, value: String, unit: String?) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel(label)
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text(value)
                    .font(.system(size: 28, weight: .medium, design: .monospaced))
                    .foregroundStyle(PulseColor.text)
                if let unit {
                    Text(unit)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(PulseColor.text3)
                }
            }
        }
        .padding(PulseSpacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var prCard: some View {
        HStack(spacing: PulseSpacing.l) {
            ZStack {
                Circle()
                    .fill(accent.color)
                    .frame(width: 44, height: 44)
                Image(systemName: "trophy.fill")
                    .foregroundStyle(accent.ink)
            }
            VStack(alignment: .leading, spacing: 2) {
                MicroLabel("Personal record", color: accent.color)
                Text(completion.prsHit.joined(separator: " · "))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(PulseColor.text)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(PulseColor.text3)
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(accent.color.opacity(0.5), lineWidth: 1)
        )
    }

    private var actions: some View {
        VStack(spacing: PulseSpacing.s) {
            PrimaryButton(title: "Done", action: onDone)
            HStack(spacing: PulseSpacing.s) {
                Button { } label: {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
                .controlSize(.large)
                .buttonBorderShape(.capsule)

                Button { } label: {
                    Label("Notes", systemImage: "pencil.line")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
                .controlSize(.large)
                .buttonBorderShape(.capsule)
            }
        }
    }
}

#Preview {
    WorkoutCompletionView(completion: MockData.lastCompletion)
        .preferredColorScheme(.dark)
}
