//
//  CalibrateView.swift
//  PULSE
//
//  Screen 4 — request microphone permission. Large 140pt AI signature in
//  listening state, copy below, primary "Allow microphone" + ghost
//  "Maybe later" stacked at the bottom.
//

import SwiftUI

struct CalibrateView: View {

    @Environment(OnboardingState.self) private var state
    @State private var requesting = false

    var body: some View {
        ZStack {
            PulseColor.bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                MicroLabel("Step 3 / 3")
                    .padding(.horizontal, PulseSpacing.xl2)
                    .padding(.top, PulseSpacing.s)

                Spacer()

                center
                    .padding(.horizontal, PulseSpacing.xl4)

                Spacer()

                actions
                    .padding(.horizontal, PulseSpacing.xl2)
                    .padding(.bottom, PulseSpacing.xl4)
            }
            .padding(.top, PulseSpacing.xl4)
        }
        .navigationBarBackButtonHidden()
        .toolbar { backToolbar }
    }

    private var center: some View {
        VStack(spacing: PulseSpacing.xl4) {
            AISignature(state: .listening, size: 140)
            VStack(spacing: PulseSpacing.m) {
                Text("PULSE coaches you\nout loud.")
                    .font(PulseFont.title3)
                    .tracking(PulseTracking.display(forSize: 26))
                    .foregroundStyle(PulseColor.text)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                Text("Allow microphone access so the coach can talk you through sets and check your form between reps.")
                    .font(PulseFont.bodyLarge)
                    .foregroundStyle(PulseColor.text2)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var actions: some View {
        VStack(spacing: PulseSpacing.sm) {
            PrimaryButton(title: requesting ? "Requesting…" : "Allow microphone", isLoading: requesting) {
                Task {
                    requesting = true
                    await state.requestMicrophone()
                    requesting = false
                    state.advance(from: .calibrate)
                }
            }
            GhostButton(title: "Maybe later") {
                state.advance(from: .calibrate)
            }
        }
    }

    @ToolbarContentBuilder
    private var backToolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                state.path.removeLast()
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundStyle(PulseColor.text2)
            }
        }
    }
}

#Preview {
    OnboardingFlowView { _ in }
}
