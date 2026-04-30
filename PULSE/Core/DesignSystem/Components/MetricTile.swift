//
//  MetricTile.swift
//  PULSE
//
//  2-up compact tile: icon + label + value + optional sparkline. Used on
//  the activity dashboard and the home screen's readiness row replacement.
//

import SwiftUI

struct MetricTile: View {
    let icon: String
    let label: String
    let value: String
    var unit: String? = nil
    var series: [Double]? = nil
    var tint: Color? = nil

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        let resolvedTint = tint ?? accent.color
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            HStack(spacing: PulseSpacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(resolvedTint)
                Text(label.uppercased())
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(0.6)
                    .foregroundStyle(PulseColor.text2)
            }
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 28, weight: .medium, design: .monospaced))
                    .tracking(-0.4)
                    .foregroundStyle(PulseColor.text)
                if let unit {
                    Text(unit)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(PulseColor.text2)
                }
            }
            if let series, series.count > 1 {
                Sparkline(values: series, lineWidth: 1.2, fillUnder: true)
                    .frame(height: 40)
            }
        }
        .padding(PulseSpacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }
}
