//
//  HeroStatView.swift
//  PULSE
//
//  Animated count-up hero stat. Counts from 0 → target on appearance over
//  ~1.2s using a linear-ish easeOut interpolation. Renders the value at
//  64pt mono (matches the JSX `font-size: 64`).
//

import SwiftUI

struct HeroStatView: View {
    let target: Int            // raw kg (e.g. 31000)
    let formatted: (Double) -> String
    let unit: String
    let deltaPercent: Double
    let comparisonLabel: String

    @Environment(\.pulseAccent) private var accent
    @State private var animated: Double = 0

    var body: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel("Total volume")
            HStack(alignment: .lastTextBaseline, spacing: PulseSpacing.sm) {
                Text(formatted(animated))
                    .font(.system(size: 64, weight: .medium, design: .monospaced))
                    .tracking(-2.5) // ~ -0.04em on 64pt
                    .monospacedDigit()
                    .foregroundStyle(PulseColor.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(unit)
                    .font(.system(size: 16, design: .monospaced))
                    .foregroundStyle(PulseColor.text2)
            }
            HStack(spacing: PulseSpacing.xs) {
                Text(String(format: "↗ +%.1f%%", deltaPercent))
                    .font(.system(size: 13, design: .monospaced))
                    .foregroundStyle(accent.color)
                Text(comparisonLabel)
                    .font(PulseFont.bodySmall)
                    .foregroundStyle(PulseColor.text2)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.2)) {
                animated = Double(target)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Total volume \(formatted(Double(target))) \(unit), up \(deltaPercent) percent \(comparisonLabel)")
    }
}

#Preview {
    HeroStatView(
        target: 31000,
        formatted: { String(format: "%.1fk", $0 / 1000) },
        unit: "kg",
        deltaPercent: 12.4,
        comparisonLabel: "vs four-week average"
    )
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}
