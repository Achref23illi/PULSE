//
//  MessageBubble.swift
//  PULSE
//
//  Two render modes: AI = no bubble, just AI signature + text. User = filled
//  accent bubble with rounded corners, asymmetric bottom-right.
//

import SwiftUI

struct MessageBubble: View {
    let message: ChatMessage

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        switch message.role {
        case .assistant: assistantBubble
        case .user:      userBubble
        }
    }

    private var assistantBubble: some View {
        HStack(alignment: .top, spacing: PulseSpacing.sm) {
            AISignature(state: message.isStreaming ? .speaking : .idle, size: 20)
                .padding(.top, 2)
            Text(message.text)
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text)
                .lineSpacing(4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel("Coach: \(message.text)")
        }
        .padding(.bottom, PulseSpacing.l)
    }

    private var userBubble: some View {
        HStack {
            Spacer(minLength: 40)
            Text(message.text)
                .font(PulseFont.bodyLarge.weight(.medium))
                .foregroundStyle(accent.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    UnevenRoundedRectangle(cornerRadii: .init(
                        topLeading: 18,
                        bottomLeading: 18,
                        bottomTrailing: 4,
                        topTrailing: 18
                    ), style: .continuous)
                    .fill(accent.color)
                )
                .accessibilityLabel("You: \(message.text)")
        }
        .padding(.bottom, PulseSpacing.l)
    }
}

#Preview("Bubbles · dark") {
    VStack(alignment: .leading, spacing: 0) {
        MessageBubble(message: .init(role: .assistant, text: "Skip it. HRV's down 14ms vs your 30-day baseline."))
        MessageBubble(message: .init(role: .user, text: "Do it."))
    }
    .padding(PulseSpacing.xl)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}
