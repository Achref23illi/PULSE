//
//  ExerciseDetailView.swift
//  PULSE
//
//  Single exercise — hero photo, badge tags, prescription sets, technique
//  cues, related exercises.
//

import SwiftUI

struct ExerciseDetailView: View {

    let exercise: Exercise
    @Environment(\.pulseAccent) private var accent

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                hero
                badges
                prescription
                techniqueCues
                related
            }
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { trailingToolbar }
    }

    @ToolbarContentBuilder
    private var trailingToolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button {
            } label: {
                Image(systemName: "bookmark")
                    .font(.system(size: 14, weight: .semibold))
            }
            .buttonStyle(.glass)
            .controlSize(.small)
            .buttonBorderShape(.circle)
        }
    }

    // MARK: Sections

    private var hero: some View {
        ZStack(alignment: .bottomLeading) {
            CatalogImage(exercise.appImage)
                .frame(height: 360)
                .clipped()

            LinearGradient(
                colors: [.black.opacity(0), .black.opacity(0.7)],
                startPoint: .top, endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                Text(exercise.primaryMuscle.label)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(0.7)
                    .foregroundStyle(accent.color)
                Text(exercise.name)
                    .font(.system(size: 36, weight: .semibold))
                    .tracking(-0.8)
                    .foregroundStyle(.white)
            }
            .padding(PulseSpacing.xl2)

            VStack {
                HStack {
                    Spacer()
                    FloatingActionButton(icon: "play.fill", size: 56, prominent: true) {}
                        .padding(.top, 80)
                        .padding(.trailing, PulseSpacing.xl2)
                }
                Spacer()
            }
        }
    }

    private var badges: some View {
        HStack(spacing: PulseSpacing.xs) {
            BadgePill(label: exercise.pattern.label, tone: badgeTone(for: exercise.pattern))
            BadgePill(label: "Beginner", tone: .recovery)
            BadgePill(label: "Barbell", tone: .strength)
        }
        .padding(.horizontal, PulseSpacing.xl2)
    }

    private var prescription: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Today's prescription")
            VStack(spacing: 0) {
                ForEach(0..<4) { i in
                    HStack {
                        Text("Set \(i + 1)")
                            .font(.system(size: 14))
                            .foregroundStyle(PulseColor.text2)
                        Spacer()
                        MonoNumber("82.5", size: 16)
                        Text("kg")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(PulseColor.text3)
                        Text("·")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(PulseColor.text3)
                        MonoNumber("8", size: 16, color: accent.color)
                        Text("reps")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(PulseColor.text3)
                    }
                    .padding(.vertical, 14)
                    .padding(.horizontal, PulseSpacing.l)
                    if i < 3 {
                        Divider().background(PulseColor.border)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(PulseColor.card)
            )
        }
        .padding(.horizontal, PulseSpacing.xl2)
    }

    private var techniqueCues: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Coach cues")
            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                cue("Drive the bar in a vertical line — bar over mid-foot.", index: 1)
                cue("Elbows tucked at ~75°. Wider flares the pec, narrower loads the triceps.", index: 2)
                cue("Pause at the chest — no bouncing.", index: 3)
            }
        }
        .padding(.horizontal, PulseSpacing.xl2)
    }

    private func cue(_ text: String, index: Int) -> some View {
        HStack(alignment: .top, spacing: PulseSpacing.m) {
            Text("0\(index)")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .tracking(0.6)
                .foregroundStyle(accent.color)
                .frame(width: 24, alignment: .leading)
                .padding(.top, 2)
            Text(text)
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text)
                .lineSpacing(3)
        }
    }

    private var related: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Related lifts")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: PulseSpacing.s) {
                    ForEach(MockData.exercises.filter { $0.id != exercise.id }.prefix(4)) { ex in
                        NavigationLink(value: ex) {
                            relatedCard(for: ex)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, PulseSpacing.xl2)
            }
            .padding(.horizontal, -PulseSpacing.xl2)
        }
        .padding(.horizontal, PulseSpacing.xl2)
    }

    private func relatedCard(for ex: Exercise) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            CatalogImage(ex.appImage)
                .frame(width: 140, height: 140)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            Text(ex.name)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(PulseColor.text)
                .lineLimit(1)
            Text(ex.primaryMuscle.label)
                .font(.system(size: 9, design: .monospaced))
                .tracking(0.5)
                .foregroundStyle(PulseColor.text2)
        }
        .frame(width: 140)
    }

    private func badgeTone(for pattern: ExercisePattern) -> BadgePill.Tone {
        switch pattern {
        case .push, .pull: return .strength
        case .legs:        return .muscle
        case .core:        return .recovery
        case .conditioning: return .cardio
        }
    }
}

#Preview {
    NavigationStack {
        ExerciseDetailView(exercise: MockData.exercises[0])
    }
    .preferredColorScheme(.dark)
}
