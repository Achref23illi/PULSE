//
//  GhostButton.swift
//  PULSE
//
//  Outlined CTA built on iOS 26's `.glass` button style — translucent
//  Liquid Glass with a subtle border, system press behaviour, default
//  text colour.
//

import SwiftUI

struct GhostButton: View {
    let title: String
    var fullWidth: Bool = true
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(PulseFont.buttonGhost)
                .tracking(PulseTracking.body(forSize: 16))
                .frame(maxWidth: fullWidth ? .infinity : nil)
        }
        .buttonStyle(.glass)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .foregroundStyle(PulseColor.text)
        .opacity(isEnabled ? 1 : 0.4)
        .accessibilityLabel(title)
    }
}

#Preview("GhostButton · dark") {
    VStack(spacing: PulseSpacing.l) {
        GhostButton(title: "Begin") {}
        GhostButton(title: "Maybe later") {}
        GhostButton(title: "Disabled") {}.disabled(true)
        GhostButton(title: "Inline", fullWidth: false) {}
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}

#Preview("GhostButton · light") {
    VStack(spacing: PulseSpacing.l) {
        GhostButton(title: "Begin") {}
        GhostButton(title: "Maybe later") {}
        GhostButton(title: "Disabled") {}.disabled(true)
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.light)
}
