//
//  VolumeChart.swift
//  PULSE
//
//  Custom-styled Swift Charts area + line chart. No default chart chrome —
//  thin gridlines, accent area gradient, accent line, dot on the latest day,
//  small mono day labels underneath.
//

import SwiftUI
import Charts

struct VolumeChart: View {
    let values: [Int]
    var dayLabels: [String] = ["W", "T", "F", "S", "S", "M", "T"]

    @Environment(\.pulseAccent) private var accent

    private var data: [(day: Int, kg: Int)] {
        values.enumerated().map { ($0.offset, $0.element) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            chart
            HStack {
                ForEach(Array(dayLabels.enumerated()), id: \.offset) { idx, d in
                    Text(d)
                        .font(.system(size: 10, design: .monospaced))
                        .tracking(PulseTracking.monoSmall(forSize: 10))
                        .foregroundStyle(PulseColor.text3)
                        .frame(maxWidth: .infinity)
                        if idx < dayLabels.count - 1 { Spacer() }
                }
            }
        }
    }

    private var chart: some View {
        Chart(data, id: \.day) { row in
            // Area fill — gradient from accent → transparent
            AreaMark(
                x: .value("Day", row.day),
                y: .value("Volume", row.kg)
            )
            .interpolationMethod(.catmullRom)
            .foregroundStyle(
                LinearGradient(
                    stops: [
                        .init(color: accent.color.opacity(0.18), location: 0),
                        .init(color: accent.color.opacity(0), location: 1),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )

            // Line
            LineMark(
                x: .value("Day", row.day),
                y: .value("Volume", row.kg)
            )
            .interpolationMethod(.catmullRom)
            .foregroundStyle(accent.color)
            .lineStyle(StrokeStyle(lineWidth: 1.5))

            // Dots
            PointMark(
                x: .value("Day", row.day),
                y: .value("Volume", row.kg)
            )
            .symbolSize(row.day == data.count - 1 ? 36 : 12)
            .foregroundStyle(row.day == data.count - 1 ? accent.color : PulseColor.text2)
        }
        .chartYAxis { AxisMarks(values: .automatic(desiredCount: 3)) {
            AxisGridLine().foregroundStyle(PulseColor.border.opacity(0.6))
            AxisValueLabel().font(.system(size: 9, design: .monospaced)).foregroundStyle(PulseColor.text3)
        } }
        .chartXAxis(.hidden)
        .frame(height: 100)
    }
}

#Preview {
    VolumeChart(values: MockData.weeklyVolumeKg)
        .padding(PulseSpacing.xl2)
        .background(PulseColor.bg)
        .preferredColorScheme(.dark)
}
