//
//  WorkoutPreviewCard.swift
//  PULSE
//
//  Hero session card on Home. Photo header → coach note → start chip.
//

import SwiftUI

struct WorkoutPreviewCard: View {
    let workout: Workout
    var onStart: () -> Void

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        Button(action: onStart) {
            VStack(spacing: 0) {
                photoHeader
                bottom
            }
            .background(PulseColor.card)
            .clipShape(RoundedRectangle(cornerRadius: PulseRadius.card, style: .continuous))
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Start \(workout.title)")
        .accessibilityHint(workout.subtitle)
    }

    private var photoHeader: some View {
        PhotoPlaceholder(mood: PhotoMood(rawValue: workout.mood) ?? .bench) {
            VStack(alignment: .leading) {
                MicroLabel("Today's session", color: accent.color)
                Spacer()
                HStack(alignment: .lastTextBaseline) {
                    VStack(alignment: .leading, spacing: PulseSpacing.xxs) {
                        Text(workout.title)
                            .font(PulseFont.title3)
                            .tracking(PulseTracking.display(forSize: 26))
                            .foregroundStyle(.white)
                        Text(workout.subtitle)
                            .font(.system(size: 12, design: .monospaced))
                            .tracking(PulseTracking.monoSmall(forSize: 12))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    Spacer()
                }
            }
            .padding(PulseSpacing.xl)
        }
        .frame(height: 140)
    }

    private var bottom: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.l) {
            Divider().background(PulseColor.border)
            VStack(alignment: .leading, spacing: PulseSpacing.l) {
                Text(workout.coachNote)
                    .font(PulseFont.bodySmall)
                    .foregroundStyle(PulseColor.text2)
                    .lineSpacing(2)
                HStack(spacing: PulseSpacing.s) {
                    AISignature(state: .idle, size: 18)
                    MicroLabel("Start", color: accent.color)
                }
            }
            .padding(.horizontal, PulseSpacing.l)
            .padding(.bottom, PulseSpacing.l)
        }
    }
}

#Preview {
    WorkoutPreviewCard(workout: MockData.todaysWorkout) {}
        .padding()
        .background(PulseColor.bg)
        .preferredColorScheme(.dark)
}
