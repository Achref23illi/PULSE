//
//  WelcomeView.swift
//  PULSE
//
//  First impression. Cinematic photo, AI signature, two CTAs.
//

import SwiftUI

struct WelcomeView: View {

    var onSignIn: () -> Void
    var onSignUp: () -> Void
    @Environment(\.pulseAccent) private var accent

    var body: some View {
        ZStack {
            CatalogImage(.paywallHero)
                .ignoresSafeArea()

            LinearGradient(
                colors: [.black.opacity(0.55), .black.opacity(0.35), .black.opacity(0.7), .black.opacity(0.95)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                Spacer(minLength: 0)
                bottom
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, PulseSpacing.xl4)
        }
        .preferredColorScheme(.dark)
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
    }

    private var topBar: some View {
        HStack(alignment: .center, spacing: PulseSpacing.s) {
            ZStack {
                Circle()
                    .fill(accent.color)
                    .frame(width: 36, height: 36)
                AISignature(state: .idle, size: 22)
            }
            Text("PULSE")
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .tracking(2.5)
                .foregroundStyle(.white)
            Spacer(minLength: 0)
            Text("v0.1")
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(.white.opacity(0.55))
        }
        .frame(maxWidth: .infinity)
    }

    private var bottom: some View {
        VStack(spacing: PulseSpacing.xl2) {
            Text("A coach that's\npaying attention.")
                .font(.system(size: 34, weight: .semibold))
                .tracking(-0.5)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .frame(maxWidth: .infinity)

            Text("PULSE adapts every set, every day, to how you actually showed up.")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .frame(maxWidth: .infinity)

            VStack(spacing: PulseSpacing.s) {
                Button("Create account", action: onSignUp)
                    .buttonStyle(.glassProminent)
                    .controlSize(.large)
                    .buttonBorderShape(.capsule)
                    .tint(accent.color)
                    .foregroundStyle(accent.ink)
                    .frame(maxWidth: .infinity)

                Button("I already have one", action: onSignIn)
                    .buttonStyle(.glass)
                    .controlSize(.large)
                    .buttonBorderShape(.capsule)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity)

            HStack(spacing: 12) {
                Text("By continuing you accept our")
                    .foregroundStyle(.white.opacity(0.5))
                Button("Terms") { }
                    .foregroundStyle(.white)
                Text("and")
                    .foregroundStyle(.white.opacity(0.5))
                Button("Privacy") { }
                    .foregroundStyle(.white)
            }
            .font(.system(size: 11, design: .monospaced))
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity)
    }
}
