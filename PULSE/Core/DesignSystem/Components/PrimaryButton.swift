//
//  PrimaryButton.swift
//  PULSE
//
//  Filled accent CTA built on iOS 26's `.glassProminent` button style.
//  The accent (volt) tints the glass; system handles press state, haptics,
//  and shape automatically.
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    var isLoading: Bool = false
    var fullWidth: Bool = true
    let action: () -> Void

    @Environment(\.pulseAccent) private var accent
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .controlSize(.small)
                        .tint(accent.ink)
                } else {
                    Text(title)
                        .font(PulseFont.buttonPrimary)
                        .tracking(PulseTracking.body(forSize: 16))
                }
            }
            .frame(maxWidth: fullWidth ? .infinity : nil)
        }
        // iOS 26 Liquid Glass — capsule shape + `.large` control size matches
        // the system's native glass CTA proportions.
        .buttonStyle(.glassProminent)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .tint(accent.color)
        .foregroundStyle(accent.ink)
        .disabled(isLoading)
        .opacity(isEnabled ? 1 : 0.4)
        .accessibilityLabel(title)
        .accessibilityValue(isLoading ? "Loading" : "")
    }
}

/// Legacy press style retained for any custom buttons that opt out of the
/// system glass styles (e.g. tappable cards). New buttons should prefer
/// `.buttonStyle(.glass)` / `.glassProminent` instead.
struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .brightness(configuration.isPressed ? -0.04 : 0)
            .animation(PulseMotion.press, value: configuration.isPressed)
    }
}

#Preview("PrimaryButton · dark") {
    VStack(spacing: PulseSpacing.l) {
        PrimaryButton(title: "Continue") {}
        PrimaryButton(title: "Continue", isLoading: true) {}
        PrimaryButton(title: "Continue") {}.disabled(true)
        PrimaryButton(title: "Allow microphone") {}.pulseAccent(.coral)
        PrimaryButton(title: "Allow microphone") {}.pulseAccent(.plasma)
        PrimaryButton(title: "Save", fullWidth: false) {}
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}

#Preview("PrimaryButton · light") {
    VStack(spacing: PulseSpacing.l) {
        PrimaryButton(title: "Continue") {}
        PrimaryButton(title: "Continue", isLoading: true) {}
        PrimaryButton(title: "Continue") {}.disabled(true)
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.light)
}
