//
//  ColdOpenView.swift
//  PULSE
//
//  Screen 1 — cold open. Centered AI signature, headline fades in after 1.5s,
//  Begin button fades + slides up after another 400ms.
//

import SwiftUI

struct ColdOpenView: View {

    @Environment(OnboardingState.self) private var state
    @State private var revealed = false

    var body: some View {
        ZStack {
            GrainyMeshBackground(intensity: 0.95, accentStrength: 0.5)

            // Signature, sized to match the JSX ~88pt at the 38% vertical anchor.
            VStack {
                Spacer().frame(height: 120)
                AISignature(state: .idle, size: 88)
                Spacer()
            }

            VStack(spacing: PulseSpacing.xl3) {
                Spacer()

                Text("You don't need another app.\nYou need someone who's\npaying attention.")
                    .font(PulseFont.title2)
                    .tracking(PulseTracking.display(forSize: 28))
                    .foregroundStyle(PulseColor.text)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .padding(.horizontal, PulseSpacing.xl5)
                    .opacity(revealed ? 1 : 0)
                    .animation(PulseMotion.cinematic, value: revealed)

                Spacer().frame(height: PulseSpacing.xl5)

                GhostButton(title: "Begin") {
                    state.advance(from: nil)
                }
                .padding(.horizontal, PulseSpacing.xl2)
                .opacity(revealed ? 1 : 0)
                .offset(y: revealed ? 0 : 8)
                .animation(PulseMotion.slow.delay(0.4), value: revealed)

                Spacer().frame(height: PulseSpacing.xl7)
            }
        }
        .navigationBarBackButtonHidden()
        .task {
            try? await Task.sleep(for: .seconds(1.5))
            revealed = true
        }
    }
}

#Preview {
    OnboardingFlowView { _ in }
}
