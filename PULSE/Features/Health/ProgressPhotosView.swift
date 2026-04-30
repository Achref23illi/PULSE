//
//  ProgressPhotosView.swift
//  PULSE
//
//  Transformation grid. Compare any two snapshots side-by-side.
//

import SwiftUI

struct ProgressPhotosView: View {

    @Environment(\.pulseAccent) private var accent

    private struct Snapshot: Identifiable {
        let id = UUID()
        let monthLabel: String
        let weightKg: Double
        let mood: PhotoMood
    }

    private let snapshots: [Snapshot] = [
        .init(monthLabel: "JAN", weightKg: 86.5, mood: .iron),
        .init(monthLabel: "FEB", weightKg: 85.2, mood: .iron),
        .init(monthLabel: "MAR", weightKg: 84.4, mood: .iron),
        .init(monthLabel: "APR", weightKg: 82.5, mood: .iron),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                comparison
                grid
                addButton
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Progress photos")
        .navigationBarTitleDisplayMode(.large)
    }

    private var comparison: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Compare · Jan vs Apr")
            HStack(spacing: PulseSpacing.s) {
                photoCell(snapshots[0])
                photoCell(snapshots.last!)
            }
            HStack {
                Text("− 4.0 kg")
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundStyle(accent.color)
                Spacer()
                Text("4 months apart")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(PulseColor.text3)
            }
        }
    }

    private func photoCell(_ s: Snapshot) -> some View {
        ZStack(alignment: .bottomLeading) {
            PhotoPlaceholder(mood: s.mood) { Color.clear }
            LinearGradient(colors: [.black.opacity(0), .black.opacity(0.7)], startPoint: .top, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 2) {
                Text(s.monthLabel)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .tracking(0.6)
                    .foregroundStyle(.white.opacity(0.8))
                Text(String(format: "%.1f kg", s.weightKg))
                    .font(.system(size: 18, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white)
            }
            .padding(PulseSpacing.m)
        }
        .frame(height: 280)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var grid: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("All snapshots")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(snapshots) { s in
                    ZStack(alignment: .bottomLeading) {
                        PhotoPlaceholder(mood: s.mood) { Color.clear }
                        Text(s.monthLabel)
                            .font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .tracking(0.5)
                            .foregroundStyle(.white)
                            .padding(6)
                    }
                    .frame(height: 130)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
        }
    }

    private var addButton: some View {
        Button { } label: {
            HStack { Image(systemName: "camera"); Text("Take new snapshot") }.frame(maxWidth: .infinity)
        }
        .buttonStyle(.glassProminent)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .tint(accent.color)
        .foregroundStyle(accent.ink)
    }
}
