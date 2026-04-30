//
//  Pill.swift
//  PULSE
//
//  Filter / chip control. Mono 11/500, 0.02em tracking, 4pt radius, 1pt border.
//  Active state inverts colors to the accent fill.
//

import SwiftUI

struct Pill: View {
    let title: String
    var isActive: Bool = false
    var action: () -> Void = {}

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        Button(action: action) {
            Text(title.uppercased())
                .font(PulseFont.monoPill)
                .tracking(PulseTracking.pill(forSize: 11))
                .foregroundStyle(isActive ? accent.ink : PulseColor.text2)
                .padding(.horizontal, PulseSpacing.m)
                .padding(.vertical, 7)
                .background(isActive ? accent.color : Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: PulseRadius.pill, style: .continuous)
                        .strokeBorder(isActive ? accent.color : PulseColor.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: PulseRadius.pill, style: .continuous))
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel(title)
        .accessibilityAddTraits(isActive ? [.isButton, .isSelected] : .isButton)
    }
}

#Preview("Pill · dark") {
    HStack(spacing: PulseSpacing.s) {
        Pill(title: "All", isActive: true)
        Pill(title: "Push")
        Pill(title: "Pull")
        Pill(title: "Legs")
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}
