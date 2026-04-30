//
//  ReadinessCard.swift
//  PULSE
//
//  Two-up readiness tile. Big mono number + small detail line.
//

import SwiftUI

struct ReadinessCard: View {
    let title: String
    let value: String
    let suffix: String
    let detail: String
    let useAccent: Bool

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: PulseSpacing.sm) {
                MicroLabel(title)
                HStack(alignment: .lastTextBaseline, spacing: PulseSpacing.xxs) {
                    MonoNumber(value, size: 48, weight: .medium,
                               color: useAccent ? accent.color : PulseColor.text)
                    if !suffix.isEmpty {
                        MonoNumber(suffix, size: 14, color: PulseColor.text3)
                    }
                }
                Text(detail.uppercased())
                    .font(.system(size: 11, design: .monospaced))
                    .tracking(PulseTracking.monoSmall(forSize: 11))
                    .foregroundStyle(PulseColor.text2)
            }
        }
    }
}

#Preview {
    HStack(spacing: PulseSpacing.sm) {
        ReadinessCard(title: "Recovery", value: "62", suffix: "/100", detail: "↓ 18 from avg", useAccent: true)
        ReadinessCard(title: "Readiness", value: "78", suffix: "", detail: "HRV 64MS · RHR 52", useAccent: false)
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}
