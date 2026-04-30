//
//  InsightsView.swift
//  PULSE
//
//  Magazine-spread layout: hero stat → custom chart → metric grid →
//  editor's note.
//

import SwiftUI

struct InsightsView: View {
    @State private var state = InsightsState()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl4) {
                header
                hero
                chart
                metrics
                note
            }
            .padding(.bottom, PulseSpacing.xl5)
        }
        .background(PulseColor.bg)
    }

    private var header: some View {
        HStack {
            MicroLabel(state.weekLabel)
            Spacer()
            AISignature(state: .idle, size: 20)
        }
        .padding(.horizontal, PulseSpacing.xl2)
        .padding(.top, PulseSpacing.m)
    }

    private var hero: some View {
        HeroStatView(
            target: state.totalVolumeKg,
            formatted: { String(format: "%.1fk", $0 / 1000) },
            unit: "kg",
            deltaPercent: state.deltaPercent,
            comparisonLabel: "vs four-week average"
        )
        .padding(.horizontal, PulseSpacing.xl2)
    }

    private var chart: some View {
        VolumeChart(values: state.weeklyVolume)
            .padding(.horizontal, PulseSpacing.xl2)
    }

    private var metrics: some View {
        MetricGrid(metrics: state.weeklyMetrics)
    }

    private var note: some View {
        EditorsNoteCard(body_: state.editorsNote)
            .padding(.horizontal, PulseSpacing.xl2)
    }
}

#Preview("Insights · dark") {
    InsightsView().preferredColorScheme(.dark)
}

#Preview("Insights · light") {
    InsightsView().preferredColorScheme(.light)
}
