//
//  Card.swift
//  PULSE
//
//  Generic surface container. 16pt radius, 20pt padding, `card` background.
//  Light mode adds a 1pt border (matches `tk.dark ? 'none' : '1px solid'`).
//

import SwiftUI

struct Card<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme

    var padding: CGFloat = PulseSpacing.xl
    var cornerRadius: CGFloat = PulseRadius.card
    var onTap: (() -> Void)?
    @ViewBuilder var content: () -> Content
    // `@ViewBuilder` lets callers pass a multi-statement closure that SwiftUI
    // composes into a view tree — analogous to a JSX fragment.

    var body: some View {
        let inner = content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(PulseColor.card)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(PulseColor.border, lineWidth: colorScheme == .light ? 1 : 0)
            )

        if let onTap {
            Button(action: onTap) { inner }
                .buttonStyle(PressableButtonStyle())
        } else {
            inner
        }
    }
}

#Preview("Card · dark") {
    VStack(spacing: PulseSpacing.l) {
        Card {
            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                MicroLabel("Today")
                Text("Push day · 6 exercises")
                    .font(PulseFont.title3)
                    .foregroundStyle(PulseColor.text)
            }
        }
        Card(onTap: {}) {
            HStack {
                MonoNumber("12,420", size: 28)
                Spacer()
                MicroLabel("Steps", color: PulseAccent.volt.color)
            }
        }
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}

#Preview("Card · light") {
    VStack(spacing: PulseSpacing.l) {
        Card {
            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                MicroLabel("Today")
                Text("Push day")
                    .font(PulseFont.title3)
                    .foregroundStyle(PulseColor.text)
            }
        }
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.light)
}
