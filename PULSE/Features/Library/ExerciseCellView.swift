//
//  ExerciseCellView.swift
//  PULSE
//
//  Single exercise card in the library grid. Photo placeholder + play
//  badge overlay + name + muscle group label below.
//

import SwiftUI

struct ExerciseCellView: View {
    let exercise: Exercise

    private var mood: PhotoMood {
        PhotoMood(rawValue: exercise.mood) ?? .iron
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.sm) {
            ZStack {
                CatalogImage(exercise.appImage)
                playBadge
            }
            .frame(height: 150)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: PulseRadius.small, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                    .font(.system(size: 14, weight: .medium))
                    .tracking(PulseTracking.body(forSize: 14))
                    .foregroundStyle(PulseColor.text)
                MicroLabel(exercise.primaryMuscle.label)
            }
            .padding(.horizontal, 2)
        }
        .accessibilityLabel("\(exercise.name), \(exercise.primaryMuscle.label)")
    }

    private var playBadge: some View {
        ZStack {
            Circle()
                .fill(Color.black.opacity(0.4))
                .overlay(
                    Circle()
                        .strokeBorder(Color.white.opacity(0.5), lineWidth: 1)
                )
                .frame(width: 32, height: 32)
            Triangle()
                .fill(.white)
                .frame(width: 10, height: 10)
                .offset(x: 1)
        }
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

#Preview {
    ExerciseCellView(exercise: MockData.exercises[0])
        .padding()
        .background(PulseColor.bg)
        .preferredColorScheme(.dark)
}
