//
//  MetricGrid.swift
//  PULSE
//
//  2×2 metric grid with hairline dividers. Background of each cell is `bg`;
//  the divider effect comes from a 1pt outer border + 1pt internal gaps.
//

import SwiftUI

struct MetricGrid: View {
    let metrics: [(label: String, value: String, sub: String)]

    var body: some View {
        let pairs = stride(from: 0, to: metrics.count, by: 2).map {
            (metrics[$0], metrics.indices.contains($0 + 1) ? metrics[$0 + 1] : nil)
        }

        VStack(spacing: 1) {
            ForEach(Array(pairs.enumerated()), id: \.offset) { _, pair in
                HStack(spacing: 1) {
                    cell(pair.0)
                    if let second = pair.1 {
                        cell(second)
                    } else {
                        cell(("", "", "")).opacity(0)
                    }
                }
            }
        }
        .background(PulseColor.border)
        .overlay(
            Rectangle().stroke(PulseColor.border, lineWidth: 1)
        )
    }

    private func cell(_ m: (label: String, value: String, sub: String)) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel(m.label)
            MonoNumber(m.value, size: 28, weight: .medium)
            Text(m.sub)
                .font(.system(size: 10, design: .monospaced))
                .tracking(PulseTracking.monoSmall(forSize: 10))
                .foregroundStyle(PulseColor.text3)
        }
        .padding(PulseSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PulseColor.bg)
    }
}

#Preview {
    MetricGrid(metrics: MockData.weeklyMetrics)
        .padding(PulseSpacing.l)
        .background(PulseColor.bg)
        .preferredColorScheme(.dark)
}
