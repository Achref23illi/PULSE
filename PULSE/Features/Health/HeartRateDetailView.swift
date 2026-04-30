//
//  HeartRateDetailView.swift
//  PULSE
//
//  Heart rate zones + day timeline.
//

import SwiftUI
import Charts

struct HeartRateDetailView: View {

    @Environment(\.pulseAccent) private var accent

    private struct Zone: Identifiable {
        let id = UUID()
        let name: String
        let range: String
        let minutes: Int
        let color: Color
    }

    private let zones: [Zone] = [
        .init(name: "Z1 · Recovery",     range: "<108 bpm",   minutes: 184, color: Color(hex: "#7AF0FF")),
        .init(name: "Z2 · Aerobic",      range: "108–135",    minutes: 56,  color: Color(hex: "#A8E6A1")),
        .init(name: "Z3 · Tempo",        range: "135–155",    minutes: 24,  color: Color(hex: "#D4FF3A")),
        .init(name: "Z4 · Threshold",    range: "155–172",    minutes: 11,  color: Color(hex: "#FFB347")),
        .init(name: "Z5 · Anaerobic",    range: ">172",       minutes: 4,   color: Color(hex: "#FF4D6E")),
    ]

    private let timeline: [(hour: Int, bpm: Int)] = (0..<24).map { h in
        let base = 60 + Int(20 * sin(Double(h) / 4))
        let spike = (10...11).contains(h) ? 90 : 0
        return (h, base + spike + Int.random(in: -5...10))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                hero
                timelineChart
                zoneList
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Heart rate")
        .navigationBarTitleDisplayMode(.large)
    }

    private var hero: some View {
        HStack(alignment: .lastTextBaseline, spacing: PulseSpacing.l) {
            VStack(alignment: .leading, spacing: 4) {
                MicroLabel("Resting")
                CountUpNumber(target: 52, size: 56, color: PulseColor.text) { String(Int($0)) }
                Text("bpm").font(.system(size: 11, design: .monospaced)).foregroundStyle(PulseColor.text3)
            }
            Spacer()
            VStack(alignment: .leading, spacing: 4) {
                MicroLabel("Max today")
                CountUpNumber(target: 158, size: 56, color: accent.color) { String(Int($0)) }
                Text("bpm").font(.system(size: 11, design: .monospaced)).foregroundStyle(PulseColor.text3)
            }
        }
    }

    private var timelineChart: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Today")
            Chart(timeline, id: \.hour) { row in
                LineMark(x: .value("Hour", row.hour), y: .value("BPM", row.bpm))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(accent.color)
                    .lineStyle(StrokeStyle(lineWidth: 1.5))
                AreaMark(x: .value("Hour", row.hour), y: .value("BPM", row.bpm))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(LinearGradient(colors: [accent.color.opacity(0.25), .clear], startPoint: .top, endPoint: .bottom))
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

    private var zoneList: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Zones · last 24h")
            VStack(spacing: 0) {
                ForEach(zones) { z in
                    HStack(spacing: PulseSpacing.l) {
                        Circle().fill(z.color).frame(width: 8, height: 8)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(z.name).font(.system(size: 14, weight: .semibold)).foregroundStyle(PulseColor.text)
                            Text(z.range).font(.system(size: 10, design: .monospaced)).foregroundStyle(PulseColor.text3)
                        }
                        Spacer()
                        Text("\(z.minutes / 60)h \(z.minutes % 60)m")
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundStyle(PulseColor.text)
                    }
                    .padding(.horizontal, PulseSpacing.l).padding(.vertical, 12)
                    if z.id != zones.last?.id { Divider().background(PulseColor.border) }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(PulseColor.card)
            )
        }
    }
}
