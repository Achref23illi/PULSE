//
//  SleepDetailView.swift
//  PULSE
//
//  Sleep stages, total hours, weekly trend.
//

import SwiftUI
import Charts

struct SleepDetailView: View {

    @Environment(\.pulseAccent) private var accent

    private struct Stage: Identifiable {
        let id = UUID()
        let label: String
        let minutes: Int
        let color: Color
    }

    private let stages: [Stage] = [
        .init(label: "Deep",  minutes: 78,  color: Color(hex: "#7AF0FF")),
        .init(label: "REM",   minutes: 92,  color: Color(hex: "#A29BFF")),
        .init(label: "Core",  minutes: 198, color: Color(hex: "#D4FF3A")),
        .init(label: "Awake", minutes: 14,  color: Color(hex: "#5C5C64")),
    ]

    private var totalMinutes: Int { stages.map(\.minutes).reduce(0, +) }
    private var totalHours: Double { Double(totalMinutes) / 60 }

    private let weeklyHours: [Double] = [6.4, 7.2, 6.0, 7.6, 7.1, 8.2, 6.4]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                hero
                stageBar
                stagesList
                weekly
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Sleep")
        .navigationBarTitleDisplayMode(.large)
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel("Last night")
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                CountUpNumber(target: totalHours, size: 64, color: PulseColor.text) { String(format: "%.1f", $0) }
                Text("hrs")
                    .font(.system(size: 16, design: .monospaced))
                    .foregroundStyle(PulseColor.text2)
            }
            Text("↓ 1.6h vs your 7-day average")
                .font(.system(size: 13, design: .monospaced))
                .foregroundStyle(PulseColor.error)
        }
    }

    private var stageBar: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel("Stages")
            HStack(spacing: 2) {
                ForEach(stages) { s in
                    Rectangle()
                        .fill(s.color)
                        .frame(height: 16)
                        .frame(maxWidth: .infinity)
                        .layoutPriority(Double(s.minutes))
                }
            }
            .clipShape(Capsule())
        }
    }

    private var stagesList: some View {
        VStack(spacing: 0) {
            ForEach(stages) { s in
                HStack(spacing: PulseSpacing.l) {
                    Circle().fill(s.color).frame(width: 8, height: 8)
                    Text(s.label).font(PulseFont.bodyLarge).foregroundStyle(PulseColor.text)
                    Spacer()
                    Text("\(s.minutes / 60)h \(s.minutes % 60)m")
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundStyle(PulseColor.text)
                }
                .padding(.horizontal, PulseSpacing.l)
                .padding(.vertical, 14)
                if s.id != stages.last?.id {
                    Divider().background(PulseColor.border)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var weekly: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("This week")
            Chart(0..<weeklyHours.count, id: \.self) { i in
                BarMark(
                    x: .value("Day", ["M","T","W","T","F","S","S"][i]),
                    y: .value("Hrs", weeklyHours[i]),
                    width: .ratio(0.5)
                )
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .foregroundStyle(weeklyHours[i] >= 7 ? accent.color : PulseColor.text3.opacity(0.6))
            }
            .frame(height: 160)
            .chartYAxis { AxisMarks { _ in AxisValueLabel().foregroundStyle(PulseColor.text3) } }
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }
}
