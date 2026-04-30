//
//  FeedbackCard.swift
//  PULSE
//
//  Slide-up insight card overlaid on the camera. Phase 7 ships hard-coded
//  copy; Phase 8 replaces with Claude-generated form analysis.
//

import SwiftUI

struct FeedbackCard: View {
    let label: String
    let attributedBody: AttributedString

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.sm) {
            HStack(spacing: PulseSpacing.s) {
                AISignature(state: .insight, size: 16)
                MicroLabel(label, color: accent.color)
            }
            Text(attributedBody)
                .font(PulseFont.body.weight(.medium))
                .lineSpacing(3)
                .foregroundStyle(.white)
        }
        .padding(PulseSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: PulseRadius.card, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: PulseRadius.card, style: .continuous)
                        .fill(Color(hex: "#131316").opacity(0.8))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PulseRadius.card, style: .continuous)
                        .strokeBorder(PulseColor.border, lineWidth: 1)
                )
        )
    }
}

extension FeedbackCard {
    /// Convenience builder that wraps the accent-styled span for numeric
    /// emphasis (e.g. "drifted forward 4cm").
    static func mockBenchPress() -> FeedbackCard {
        var body = AttributedString("Bar path drifted forward ")
        var emphasised = AttributedString("4cm")
        emphasised.font = .system(size: 18, weight: .semibold, design: .monospaced)
        emphasised.foregroundColor = PulseAccent.volt.color
        body.append(emphasised)
        body.append(AttributedString(" on rep 7. Watch your right elbow."))
        return FeedbackCard(label: "Set 3 · Rep 7", attributedBody: body)
    }
}
