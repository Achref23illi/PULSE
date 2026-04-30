//
//  HomeView.swift
//  PULSE
//
//  Today screen — elevated. Greeting → hero session card with progress ring →
//  4 metric tiles → recommendations with badge tags → recent PRs.
//

import SwiftUI

struct HomeView: View {

    @State private var state = HomeState()
    @Environment(User.self) private var user
    @Environment(\.pulseAccent) private var accent

    var onStartWorkout: (Workout) -> Void = { _ in }
    var onTapCoach: () -> Void = {}
    var onSelectExercise: (Exercise) -> Void = { _ in }
    var onOpenActivity: () -> Void = {}
    var onOpenSchedule: () -> Void = {}

    @State private var presentingVoice: Bool = false

    private var activity: ActivitySnapshot { MockData.todayActivity }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                header
                    .padding(.horizontal, PulseSpacing.xl2)

                heroSession
                    .padding(.horizontal, PulseSpacing.l)

                metricRow
                    .padding(.horizontal, PulseSpacing.l)

                recommendations
                    .padding(.horizontal, PulseSpacing.xl2)

                prSection
                    .padding(.horizontal, PulseSpacing.xl2)

                aiCallToAction
                    .padding(.horizontal, PulseSpacing.xl2)
                    .padding(.bottom, 120)
            }
            .padding(.top, PulseSpacing.s)
        }
        .background(GrainyMeshBackground())
        .refreshable { await state.refresh() }
        .fullScreenCover(isPresented: $presentingVoice) {
            AIVoiceView(onClose: { presentingVoice = false })
        }
    }

    private var aiCallToAction: some View {
        Button {
            Haptics.play(.logSet)
            presentingVoice = true
        } label: {
            HStack(spacing: PulseSpacing.l) {
                AIVoiceOrb(phase: 0, listening: true, accent: accent.color)
                    .frame(width: 56, height: 56)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Talk to PULSE")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("Hands-free coaching · ask anything")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.7))
                }

                Spacer()

                Image(systemName: "waveform")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding(PulseSpacing.l)
            .frame(maxWidth: .infinity)
            .background(
                ZStack {
                    AIButtonMeshBackground()
                    Color.black.opacity(0.25)
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Talk to PULSE coach")
    }

    // MARK: Sections

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 6) {
                MicroLabel(state.dateLabel)
                Text("\(state.greeting) \(user.name).")
                    .font(.system(size: 26, weight: .semibold))
                    .tracking(-0.5)
                    .foregroundStyle(PulseColor.text)
                    .lineLimit(2)
            }
            Spacer()
            Button(action: onTapCoach) {
                ZStack {
                    Circle()
                        .fill(PulseColor.card)
                        .frame(width: 44, height: 44)
                    AISignature(state: .idle, size: 24)
                }
            }
            .accessibilityLabel("Open coach")
        }
    }

    private var heroSession: some View {
        Button { onStartWorkout(state.workout) } label: {
            ZStack {
                CatalogImage(.heroPush)

                LinearGradient(
                    stops: [
                        .init(color: .black.opacity(0.45), location: 0.0),
                        .init(color: .black.opacity(0.15), location: 0.35),
                        .init(color: .black.opacity(0.55), location: 0.7),
                        .init(color: .black.opacity(0.92), location: 1.0),
                    ],
                    startPoint: .top, endPoint: .bottom
                )

                VStack(alignment: .leading) {
                    HStack {
                        GlassChip(label: "Today's session", icon: "circle.fill", tint: accent.color, prominent: false)
                        Spacer()
                        progressBadge
                    }
                    Spacer()
                    VStack(alignment: .leading, spacing: 6) {
                        Text(state.workout.title)
                            .font(.system(size: 32, weight: .semibold))
                            .tracking(-0.6)
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.7), radius: 8, y: 1)
                        Text(state.workout.subtitle)
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .tracking(0.5)
                            .foregroundStyle(.white.opacity(0.85))
                            .shadow(color: .black.opacity(0.7), radius: 4, y: 1)
                    }
                    HStack(alignment: .bottom) {
                        Text(state.workout.coachNote)
                            .font(PulseFont.bodySmall)
                            .foregroundStyle(.white.opacity(0.9))
                            .lineLimit(3)
                            .lineSpacing(2)
                            .multilineTextAlignment(.leading)
                            .shadow(color: .black.opacity(0.85), radius: 6, y: 1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.trailing, 64)

                        FloatingActionButton(icon: "play.fill", size: 52, prominent: true) {
                            onStartWorkout(state.workout)
                        }
                    }
                    .padding(.top, PulseSpacing.s)
                }
                .padding(PulseSpacing.xl)
            }
            .frame(height: 340)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var progressBadge: some View {
        let recovery = Double(MockData.readiness.recovery) / 100
        return ZStack {
            Circle()
                .stroke(.white.opacity(0.25), lineWidth: 3)
                .frame(width: 56, height: 56)
            Circle()
                .trim(from: 0, to: recovery)
                .stroke(accent.color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 56, height: 56)
            VStack(spacing: -2) {
                Text("\(Int(recovery * 100))%")
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white)
                Text("RECOVERY")
                    .font(.system(size: 7, weight: .semibold, design: .monospaced))
                    .tracking(0.5)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .padding(8)
        .background(.ultraThinMaterial, in: Circle())
    }

    private var metricRow: some View {
        Button(action: onOpenActivity) {
            HStack(spacing: PulseSpacing.s) {
                tile(icon: "heart.fill",
                     label: "HR",
                     value: "\(activity.heartRateBpm)",
                     unit: "bpm",
                     series: activity.heartRateSeries.map(Double.init),
                     tint: Color(hex: "#FF4D6E"))
                tile(icon: "flame.fill",
                     label: "Cal",
                     value: shortFormat(activity.calories),
                     unit: "kcal",
                     series: nil,
                     tint: Color(hex: "#FFB347"))
                tile(icon: "shoeprints.fill",
                     label: "Steps",
                     value: shortFormat(activity.steps),
                     unit: nil,
                     series: nil,
                     tint: accent.color)
            }
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func tile(icon: String, label: String, value: String, unit: String?, series: [Double]?, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.xs) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(tint)
                Text(label.uppercased())
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .tracking(0.6)
                    .foregroundStyle(PulseColor.text2)
            }
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 22, weight: .medium, design: .monospaced))
                    .foregroundStyle(PulseColor.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
                if let unit {
                    Text(unit)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(PulseColor.text3)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let series, series.count > 1 {
                Sparkline(values: series, lineWidth: 1.0, fillUnder: true)
                    .frame(height: 22)
            } else {
                Color.clear.frame(height: 22)
            }
        }
        .padding(PulseSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var recommendations: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            HStack {
                MicroLabel("Recommended for today")
                Spacer()
                Button(action: onOpenSchedule) {
                    Text("Schedule")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(accent.color)
                }
            }
            VStack(spacing: PulseSpacing.s) {
                ForEach(state.workout.blocks.prefix(3)) { block in
                    Button {
                        onSelectExercise(block.exercise)
                    } label: {
                        recommendationRow(exercise: block.exercise, sets: block.sets.count)
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
        }
    }

    private func recommendationRow(exercise: Exercise, sets: Int) -> some View {
        HStack(spacing: PulseSpacing.l) {
            CatalogImage(exercise.appImage)
                .frame(width: 60, height: 60)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(PulseColor.text)
                HStack(spacing: PulseSpacing.s) {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 10))
                        Text("\(sets * 2) min")
                            .font(.system(size: 11, design: .monospaced))
                    }
                    Text("·")
                    Text("\(sets) sets")
                        .font(.system(size: 11, design: .monospaced))
                }
                .foregroundStyle(PulseColor.text2)
            }

            Spacer()

            BadgePill(label: exercise.pattern.label, tone: badgeTone(for: exercise.pattern))
        }
        .padding(PulseSpacing.m)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var prSection: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Recent PRs")
            VStack(spacing: 0) {
                ForEach(Array(state.prs.enumerated()), id: \.element.id) { idx, pr in
                    PRRow(pr: pr)
                        .padding(.horizontal, PulseSpacing.l)
                    if idx < state.prs.count - 1 {
                        Divider().background(PulseColor.border)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(PulseColor.card)
            )
        }
    }

    private func badgeTone(for pattern: ExercisePattern) -> BadgePill.Tone {
        switch pattern {
        case .push, .pull: return .strength
        case .legs:        return .muscle
        case .core:        return .recovery
        case .conditioning: return .cardio
        }
    }

    private func shortFormat(_ n: Int) -> String {
        if n >= 1000 { return String(format: "%.1fk", Double(n) / 1000) }
        return "\(n)"
    }
}

#Preview {
    HomeView()
        .environment(User())
        .preferredColorScheme(.dark)
}
