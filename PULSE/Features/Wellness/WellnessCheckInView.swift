//
//  WellnessCheckInView.swift
//  PULSE
//
//  Morning self-report: sleep hours, soreness areas, mood. Feeds the coach's
//  daily prescription. Designed as a single-screen sheet.
//

import SwiftUI

struct WellnessCheckInView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.pulseAccent) private var accent

    @State private var sleepHours: Double = 7
    @State private var sorenessAreas: Set<String> = []
    @State private var mood: Mood = .focused
    @State private var energy: Double = 0.7
    @State private var stress: Double = 0.4

    enum Mood: String, CaseIterable, Identifiable {
        case sluggish, neutral, focused, lit
        var id: String { rawValue }
        var label: String {
            switch self {
            case .sluggish: return "Sluggish"
            case .neutral:  return "Neutral"
            case .focused:  return "Focused"
            case .lit:      return "Lit"
            }
        }
        var emoji: String {
            switch self {
            case .sluggish: return "💤"
            case .neutral:  return "·"
            case .focused:  return "◇"
            case .lit:      return "✦"
            }
        }
    }

    private let bodyAreas = ["Shoulders", "Lower back", "Quads", "Hams", "Glutes", "Calves", "Wrists", "Knees"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                    header
                    sleepSection
                    moodSection
                    energySection
                    stressSection
                    sorenessSection
                    submit
                }
                .padding(.horizontal, PulseSpacing.xl2)
                .padding(.top, PulseSpacing.s)
                .padding(.bottom, 120)
            }
            .background(PulseColor.bg)
            .navigationTitle("Morning check-in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .buttonStyle(.glass)
                    .controlSize(.small)
                    .buttonBorderShape(.circle)
                }
            }
        }
    }

    // MARK: Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            AISignature(state: .listening, size: 40)
            Text("How did you wake up?")
                .font(.system(size: 28, weight: .semibold))
                .tracking(-0.5)
                .foregroundStyle(PulseColor.text)
            Text("This shapes today's plan. Be honest — I won't lower the load if you exaggerate.")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text2)
                .lineSpacing(2)
        }
    }

    private var sleepSection: some View {
        sectionCard(label: "SLEEP", trailing: String(format: "%.1f hrs", sleepHours)) {
            Slider(value: $sleepHours, in: 3...11, step: 0.5)
                .tint(accent.color)
            HStack {
                Text("3h")
                Spacer()
                Text("8h target")
                    .foregroundStyle(accent.color)
                Spacer()
                Text("11h")
            }
            .font(.system(size: 10, design: .monospaced))
            .foregroundStyle(PulseColor.text3)
        }
    }

    private var moodSection: some View {
        sectionCard(label: "MOOD") {
            HStack(spacing: PulseSpacing.s) {
                ForEach(Mood.allCases) { m in
                    let active = m == mood
                    Button {
                        Haptics.play(.selection)
                        mood = m
                    } label: {
                        VStack(spacing: 6) {
                            Text(m.emoji)
                                .font(.system(size: 20))
                            Text(m.label.uppercased())
                                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                .tracking(0.5)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(active ? accent.color : Color.clear)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(active ? accent.color : PulseColor.border, lineWidth: 1)
                    )
                    .foregroundStyle(active ? accent.ink : PulseColor.text)
                }
            }
        }
    }

    private var energySection: some View {
        sectionCard(label: "ENERGY", trailing: "\(Int(energy * 100))%") {
            Slider(value: $energy, in: 0...1)
                .tint(accent.color)
        }
    }

    private var stressSection: some View {
        sectionCard(label: "STRESS", trailing: "\(Int(stress * 100))%") {
            Slider(value: $stress, in: 0...1)
                .tint(Color(hex: "#FF4D6E"))
        }
    }

    private var sorenessSection: some View {
        sectionCard(label: "SORE TODAY?") {
            FlowLayout(spacing: 6) {
                ForEach(bodyAreas, id: \.self) { area in
                    sorenessChip(area)
                }
            }
        }
    }

    @ViewBuilder
    private func sorenessChip(_ area: String) -> some View {
        let active = sorenessAreas.contains(area)
        if active {
            Button { toggleSoreness(area) } label: {
                Text(area)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .tracking(0.4)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.small)
            .buttonBorderShape(.capsule)
            .tint(Color(hex: "#FF4D6E"))
            .foregroundStyle(.white)
        } else {
            Button { toggleSoreness(area) } label: {
                Text(area)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .tracking(0.4)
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

    private func toggleSoreness(_ area: String) {
        Haptics.play(.selection)
        if sorenessAreas.contains(area) {
            sorenessAreas.remove(area)
        } else {
            sorenessAreas.insert(area)
        }
    }

    private func sectionCard<Content: View>(
        label: String,
        trailing: String? = nil,
        @ViewBuilder _ content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            HStack {
                MicroLabel(label)
                Spacer()
                if let trailing {
                    Text(trailing)
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundStyle(PulseColor.text)
                }
            }
            content()
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var submit: some View {
        PrimaryButton(title: "Log check-in") {
            dismiss()
        }
    }
}

/// Naive flow layout for tag chips. Available natively as `Layout` in iOS 16+.
private struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        var height: CGFloat = 0
        var rowHeight: CGFloat = 0
        var x: CGFloat = 0
        for view in subviews {
            let s = view.sizeThatFits(.unspecified)
            if x + s.width > width {
                height += rowHeight + spacing
                rowHeight = 0
                x = 0
            }
            x += s.width + spacing
            rowHeight = max(rowHeight, s.height)
        }
        height += rowHeight
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x: CGFloat = bounds.minX
        var y: CGFloat = bounds.minY
        var rowHeight: CGFloat = 0
        for view in subviews {
            let s = view.sizeThatFits(.unspecified)
            if x + s.width > bounds.maxX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            x += s.width + spacing
            rowHeight = max(rowHeight, s.height)
        }
    }
}

#Preview {
    WellnessCheckInView()
        .preferredColorScheme(.dark)
}
