//
//  InsightsFeedView.swift
//  PULSE
//
//  Coach insight cards. Each card gets a tone-coloured stripe + AI signature
//  + headline + body + optional metric. Tap → opens a detail sheet (TBD).
//

import SwiftUI

struct InsightsFeedView: View {

    @Environment(\.pulseAccent) private var accent
    private var insights: [CoachInsight] { MockData.coachInsights }

    var body: some View {
        ScrollView {
            VStack(spacing: PulseSpacing.l) {
                quickRow
                ForEach(insights) { insight in
                    InsightCard(insight: insight)
                }
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Coach")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    ChatView(onClose: {})
                } label: {
                    Label("Chat", systemImage: "bubble.left.and.bubble.right")
                        .labelStyle(.iconOnly)
                        .font(.system(size: 14, weight: .semibold))
                }
                .buttonStyle(.glass)
                .controlSize(.small)
                .buttonBorderShape(.circle)
            }
        }
    }

    private var quickRow: some View {
        HStack(spacing: PulseSpacing.s) {
            quickTile(route: .weeklyReview, icon: "newspaper.fill", title: "Weekly\nreview")
            quickTile(route: .messages,     icon: "bubble.left.fill", title: "Messages\n+ DMs")
            quickTile(route: .challenges,   icon: "flag.checkered", title: "Active\nchallenges")
        }
    }

    private func quickTile(route: AppRoute, icon: String, title: String) -> some View {
        NavigationLink(value: route) {
            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(accent.color)
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(PulseColor.text)
                    .multilineTextAlignment(.leading)
            }
            .padding(PulseSpacing.l)
            .frame(maxWidth: .infinity, minHeight: 90, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(PulseColor.card)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }
}

struct InsightCard: View {
    let insight: CoachInsight

    @Environment(\.pulseAccent) private var accent

    private var toneColor: Color {
        switch insight.tone {
        case .observation:   return accent.color
        case .recommendation: return Color(hex: "#7AF0FF")
        case .alert:         return Color(hex: "#FF4D6E")
        case .celebration:   return Color(hex: "#D4FF3A")
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            HStack(spacing: PulseSpacing.s) {
                AISignature(
                    state: signatureState(),
                    size: 22,
                    color: toneColor
                )
                Text(toneLabel.uppercased())
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(0.7)
                    .foregroundStyle(toneColor)
                Spacer()
                Text(insight.date.formatted(.dateTime.month(.abbreviated).day()))
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(PulseColor.text3)
            }

            Text(insight.headline)
                .font(.system(size: 22, weight: .semibold))
                .tracking(-0.4)
                .foregroundStyle(PulseColor.text)
                .lineSpacing(3)

            Text(insight.body)
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text2)
                .lineSpacing(3)

            if let label = insight.metricLabel, let value = insight.metricValue {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        MicroLabel(label, color: toneColor)
                        Text(value)
                            .font(.system(size: 22, weight: .medium, design: .monospaced))
                            .foregroundStyle(PulseColor.text)
                    }
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(PulseColor.text3)
                }
                .padding(.top, PulseSpacing.s)
            }
        }
        .padding(PulseSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(PulseColor.card)
        )
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(toneColor)
                .frame(width: 3)
                .clipShape(RoundedRectangle(cornerRadius: 1.5))
                .padding(.vertical, 28)
        }
    }

    private var toneLabel: String {
        switch insight.tone {
        case .observation:    return "Observation"
        case .recommendation: return "Recommendation"
        case .alert:          return "Alert"
        case .celebration:    return "Celebration"
        }
    }

    private func signatureState() -> AISignatureState {
        switch insight.tone {
        case .observation:    return .idle
        case .recommendation: return .analyzing
        case .alert:          return .listening
        case .celebration:    return .insight
        }
    }
}

#Preview {
    NavigationStack { InsightsFeedView() }
        .preferredColorScheme(.dark)
}
