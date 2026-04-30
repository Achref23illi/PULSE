//
//  PRDetailView.swift
//  PULSE
//

import SwiftUI
import Charts

struct PRDetailView: View {

    let pr: PersonalRecord
    @Environment(\.pulseAccent) private var accent

    private let history: [(date: Date, kg: Double)] = (0..<12).map { i in
        let d = Calendar.current.date(byAdding: .month, value: -i, to: .now) ?? .now
        return (d, 100 + Double(11 - i) * 4 + Double.random(in: -2...2))
    }.reversed()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                hero
                trend
                meta
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { } label: { Image(systemName: "square.and.arrow.up") }
                    .buttonStyle(.glass).controlSize(.small).buttonBorderShape(.circle)
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel("Personal record", color: accent.color)
            Text(pr.exerciseName)
                .font(.system(size: 32, weight: .semibold))
                .tracking(-0.6)
                .foregroundStyle(PulseColor.text)
            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text(pr.value)
                    .font(.system(size: 96, weight: .medium, design: .monospaced))
                    .tracking(-2.5)
                    .foregroundStyle(accent.color)
                if !pr.unit.isEmpty {
                    Text(pr.unit)
                        .font(.system(size: 18, design: .monospaced))
                        .foregroundStyle(PulseColor.text2)
                }
            }
            Text(pr.date.formatted(date: .complete, time: .omitted))
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(PulseColor.text3)
        }
    }

    private var trend: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("All-time progression")
            Chart(history.indices, id: \.self) { i in
                LineMark(x: .value("Month", i), y: .value("Kg", history[i].kg))
                    .interpolationMethod(.monotone)
                    .foregroundStyle(accent.color)
                    .lineStyle(StrokeStyle(lineWidth: 2))
                if i == history.count - 1 {
                    PointMark(x: .value("Month", i), y: .value("Kg", history[i].kg))
                        .symbolSize(80)
                        .foregroundStyle(accent.color)
                }
            }
            .frame(height: 160)
            .chartYAxis { AxisMarks { _ in AxisGridLine().foregroundStyle(PulseColor.border.opacity(0.5)); AxisValueLabel().foregroundStyle(PulseColor.text3) } }
            .chartXAxis(.hidden)
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var meta: some View {
        VStack(spacing: 0) {
            row("Previous best", "147.5 kg · Mar 14")
            Divider().background(PulseColor.border)
            row("All-time gain", "+ 52.5 kg over 11 months")
            Divider().background(PulseColor.border)
            row("Recovery on PR day", "78 / 100")
            Divider().background(PulseColor.border)
            row("HRV that morning", "64 ms")
        }
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(PulseFont.bodyLarge).foregroundStyle(PulseColor.text2)
            Spacer()
            Text(value).font(.system(size: 13, weight: .semibold, design: .monospaced)).foregroundStyle(PulseColor.text)
        }
        .padding(.horizontal, PulseSpacing.l).padding(.vertical, 14)
    }
}
