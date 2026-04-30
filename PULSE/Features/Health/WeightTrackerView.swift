//
//  WeightTrackerView.swift
//  PULSE
//

import SwiftUI
import Charts

struct WeightTrackerView: View {

    @Environment(\.pulseAccent) private var accent
    @State private var range: TimeRange = .month

    private let history: [(date: Date, kg: Double)] = (0..<30).map { i in
        let date = Calendar.current.date(byAdding: .day, value: -i, to: .now) ?? .now
        let trend = 82.0 - Double(i) * 0.05
        let noise = Double.random(in: -0.6...0.6)
        return (date, trend + noise)
    }.reversed()

    private var current: Double { history.last?.kg ?? 82 }
    private var prev: Double { history.first?.kg ?? 82 }
    private var delta: Double { current - prev }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                hero
                SegmentedTimeRange(range: $range)
                chart
                logButton
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Bodyweight")
        .navigationBarTitleDisplayMode(.large)
    }

    private var hero: some View {
        HStack(alignment: .lastTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                MicroLabel("Today")
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    CountUpNumber(target: current, size: 56, color: PulseColor.text) { String(format: "%.1f", $0) }
                    Text("kg").font(.system(size: 14, design: .monospaced)).foregroundStyle(PulseColor.text2)
                }
                HStack(spacing: 4) {
                    Image(systemName: delta < 0 ? "arrow.down" : "arrow.up")
                    Text(String(format: "%.1f kg / month", abs(delta)))
                }
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(delta < 0 ? accent.color : PulseColor.error)
            }
            Spacer()
        }
    }

    private var chart: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Trend")
            Chart(history.indices, id: \.self) { i in
                LineMark(x: .value("Day", i), y: .value("Kg", history[i].kg))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(accent.color)
                    .lineStyle(StrokeStyle(lineWidth: 1.8))
                AreaMark(x: .value("Day", i), y: .value("Kg", history[i].kg))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(LinearGradient(colors: [accent.color.opacity(0.25), .clear], startPoint: .top, endPoint: .bottom))
                if i == history.count - 1 {
                    PointMark(x: .value("Day", i), y: .value("Kg", history[i].kg))
                        .symbolSize(60).foregroundStyle(accent.color)
                }
            }
            .chartYAxis { AxisMarks { _ in AxisGridLine().foregroundStyle(PulseColor.border.opacity(0.5)); AxisValueLabel().foregroundStyle(PulseColor.text3) } }
            .chartXAxis(.hidden)
            .frame(height: 180)
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var logButton: some View {
        Button { } label: {
            HStack { Image(systemName: "scalemass"); Text("Log weight") }.frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .foregroundStyle(accent.color)
    }
}
