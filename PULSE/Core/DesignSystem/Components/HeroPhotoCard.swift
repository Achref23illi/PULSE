//
//  HeroPhotoCard.swift
//  PULSE
//
//  Large editorial photo card with a layered glass strap at the bottom.
//  The strap holds the title + subtitle and an optional progress chip.
//

import SwiftUI

struct HeroPhotoCard: View {
    let mood: PhotoMood
    let eyebrow: String
    let title: String
    let subtitle: String
    var progress: Double? = nil    // 0…1 — shows ring + percent badge if non-nil
    var onTap: () -> Void = {}

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .bottom) {
                PhotoPlaceholder(mood: mood) {
                    Color.clear
                }
                .overlay(alignment: .topLeading) {
                    HStack {
                        GlassChip(label: eyebrow, prominent: false)
                        Spacer()
                        if let progress {
                            ringBadge(progress: progress)
                        }
                    }
                    .padding(PulseSpacing.l)
                }
                strap
            }
            .frame(height: 220)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var strap: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(PulseFont.title3)
                .tracking(PulseTracking.display(forSize: 26))
                .foregroundStyle(.white)
            Text(subtitle)
                .font(.system(size: 12, design: .monospaced))
                .tracking(0.5)
                .foregroundStyle(.white.opacity(0.7))
        }
        .padding(PulseSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [.black.opacity(0), .black.opacity(0.6)],
                startPoint: .top, endPoint: .bottom
            )
        )
    }

    private func ringBadge(progress: Double) -> some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.2), lineWidth: 3)
                .frame(width: 44, height: 44)
            Circle()
                .trim(from: 0, to: max(0.01, progress))
                .stroke(accent.color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 44, height: 44)
            Text("\(Int(progress * 100))%")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundStyle(.white)
        }
        .padding(8)
        .background(.ultraThinMaterial, in: Circle())
    }
}
