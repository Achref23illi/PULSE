//
//  MonoNumber.swift
//  PULSE
//
//  Tabular monospaced numeric. Used for set counts, weights, timer values, and
//  the editorial hero stat in Insights.
//

import SwiftUI

struct MonoNumber: View {
    let value: String
    var size: CGFloat = 16
    var weight: Font.Weight = .medium
    var color: Color = PulseColor.text

    init(
        _ value: String,
        size: CGFloat = 16,
        weight: Font.Weight = .medium,
        color: Color = PulseColor.text
    ) {
        self.value = value
        self.size = size
        self.weight = weight
        self.color = color
    }

    var body: some View {
        // Build the font directly so callers control size; tracking matches the
        // design's `letter-spacing: -0.01em` on mono.
        let font: Font = PulseFontFamily.hasGeistMono
            ? .custom("Geist Mono", size: size).weight(weight)
            : .system(size: size, weight: weight, design: .monospaced)

        return Text(value)
            .font(font)
            .tracking(PulseTracking.body(forSize: size))
            .monospacedDigit() // tabular nums — matches `font-variant-numeric: tabular-nums`
            .foregroundStyle(color)
    }
}

#Preview("MonoNumber · dark") {
    VStack(alignment: .leading, spacing: PulseSpacing.l) {
        MonoNumber("128", size: 16)
        MonoNumber("82.5", size: 28)
        MonoNumber("00:45", size: 28, color: PulseAccent.volt.color)
        MonoNumber("9,842", size: 96, weight: .medium)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }
    .padding(PulseSpacing.xl2)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}

#Preview("MonoNumber · light") {
    VStack(alignment: .leading, spacing: PulseSpacing.l) {
        MonoNumber("128", size: 16)
        MonoNumber("82.5", size: 28)
        MonoNumber("9,842", size: 96)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }
    .padding(PulseSpacing.xl2)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(PulseColor.bg)
    .preferredColorScheme(.light)
}
