//
//  EditorsNoteCard.swift
//  PULSE
//
//  AI-generated weekly summary block. Phase 8 ships hard-coded text; later
//  phases will wire this to a Claude-streamed weekly review.
//

import SwiftUI

struct EditorsNoteCard: View {
    let body_: String

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Editor's note")

            Text(body_)
                .font(.system(size: 17, weight: .regular))
                .tracking(PulseTracking.body(forSize: 17))
                .foregroundStyle(PulseColor.text)
                .lineSpacing(4)

            HStack(spacing: PulseSpacing.s) {
                AISignature(state: .idle, size: 16)
                Text("PULSE · 30 APR")
                    .font(.system(size: 11, design: .monospaced))
                    .tracking(PulseTracking.monoSmall(forSize: 11) * 1.5)
                    .foregroundStyle(PulseColor.text2)
            }
            .padding(.top, PulseSpacing.xs)
        }
    }
}

#Preview {
    EditorsNoteCard(body_: MockData.editorsNote)
        .padding(PulseSpacing.xl2)
        .background(PulseColor.bg)
        .preferredColorScheme(.dark)
}
