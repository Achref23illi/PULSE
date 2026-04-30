//
//  CountUpNumber.swift
//  PULSE
//
//  Mono numeric that animates from 0 → target on appear (easeOut). Useful
//  for hero stats. Reuses MonoNumber's tabular nums + Geist Mono fallback.
//

import SwiftUI

struct CountUpNumber: View {
    let target: Double
    var size: CGFloat = 64
    var weight: Font.Weight = .medium
    var color: Color? = nil
    var format: (Double) -> String

    @State private var current: Double = 0

    var body: some View {
        let resolved = color ?? PulseColor.text
        let font: Font = PulseFontFamily.hasGeistMono
            ? .custom("Geist Mono", size: size).weight(weight)
            : .system(size: size, weight: weight, design: .monospaced)

        Text(format(current))
            .font(font)
            .tracking(PulseTracking.body(forSize: size))
            .monospacedDigit()
            .foregroundStyle(resolved)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .onAppear {
                withAnimation(.easeOut(duration: 1.1)) { current = target }
            }
            .onChange(of: target) { _, new in
                withAnimation(.easeOut(duration: 0.5)) { current = new }
            }
    }
}
