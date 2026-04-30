//
//  SegmentedTimeRange.swift
//  PULSE
//
//  Liquid Glass segmented control for picking week / month / year.
//

import SwiftUI

enum TimeRange: String, CaseIterable, Identifiable {
    case week, month, year, all
    var id: String { rawValue }
    var label: String {
        switch self {
        case .week: return "WEEK"
        case .month: return "MONTH"
        case .year: return "YEAR"
        case .all: return "ALL"
        }
    }
}

struct SegmentedTimeRange: View {
    @Binding var range: TimeRange
    var options: [TimeRange] = [.week, .month, .year]

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        HStack(spacing: 6) {
            ForEach(options) { opt in
                segment(for: opt)
            }
        }
    }

    @ViewBuilder
    private func segment(for opt: TimeRange) -> some View {
        let active = range == opt
        if active {
            Button {
                Haptics.play(.selection)
                withAnimation(PulseMotion.standard) { range = opt }
            } label: {
                Text(opt.label)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .tracking(0.5)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.small)
            .buttonBorderShape(.capsule)
            .tint(accent.color)
            .foregroundStyle(accent.ink)
        } else {
            Button {
                Haptics.play(.selection)
                withAnimation(PulseMotion.standard) { range = opt }
            } label: {
                Text(opt.label)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .tracking(0.5)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
            }
            .buttonStyle(.glass)
            .controlSize(.small)
            .buttonBorderShape(.capsule)
            .tint(PulseColor.text2)
            .foregroundStyle(PulseColor.text2)
        }
    }
}
