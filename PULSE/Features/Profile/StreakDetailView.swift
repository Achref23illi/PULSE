//
//  StreakDetailView.swift
//  PULSE
//

import SwiftUI

struct StreakDetailView: View {

    @Environment(\.pulseAccent) private var accent

    private let logged: Set<Int> = {
        var s: Set<Int> = []
        for _ in 0..<47 { s.insert(Int.random(in: 0..<60)) }
        for i in 0..<10 { s.insert(i) }
        return s
    }()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                hero
                heatmap
                rules
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Streak")
        .navigationBarTitleDisplayMode(.large)
    }

    private var hero: some View {
        HStack(alignment: .lastTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                MicroLabel("Active streak")
                CountUpNumber(target: 47, size: 96, color: accent.color) { String(Int($0)) }
                Text("days")
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundStyle(PulseColor.text2)
            }
            Spacer()
            ZStack {
                Circle().fill(accent.color).frame(width: 44, height: 44)
                Image(systemName: "flame.fill").foregroundStyle(accent.ink)
            }
        }
    }

    private var heatmap: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Last 60 days")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 10), spacing: 4) {
                ForEach(0..<60, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(logged.contains(i) ? accent.color : PulseColor.border.opacity(0.4))
                        .aspectRatio(1, contentMode: .fit)
                }
            }
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var rules: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel("Rules")
            row("A logged session counts", icon: "checkmark.circle.fill")
            row("Rest days don't break it", icon: "moon.zzz.fill")
            row("One miss-day buffer per month", icon: "shield.fill")
        }
    }

    private func row(_ text: String, icon: String) -> some View {
        HStack(spacing: PulseSpacing.l) {
            Image(systemName: icon).foregroundStyle(accent.color).font(.system(size: 14, weight: .semibold)).frame(width: 22)
            Text(text).font(PulseFont.bodyLarge).foregroundStyle(PulseColor.text)
            Spacer()
        }
        .padding(.horizontal, PulseSpacing.l).padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(PulseColor.card)
        )
    }
}
