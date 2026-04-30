//
//  ForgotPasswordView.swift
//  PULSE
//

import SwiftUI

struct ForgotPasswordView: View {

    @Environment(\.dismiss) private var dismiss
    @State private var email: String = ""
    @State private var sent = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                header
                if !sent {
                    form
                } else {
                    successCard
                }
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.xl3)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            AISignature(state: .analyzing, size: 32)
            Text("Forgot your password?")
                .font(.system(size: 28, weight: .semibold))
                .tracking(-0.5)
                .foregroundStyle(PulseColor.text)
            Text("Drop in your email and we'll send a reset link.")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text2)
        }
    }

    private var form: some View {
        VStack(spacing: PulseSpacing.xl) {
            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                MicroLabel("Email")
                TextField("", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .font(PulseFont.bodyLarge)
                    .foregroundStyle(PulseColor.text)
                    .padding(.bottom, PulseSpacing.sm)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(PulseColor.border).frame(height: 1)
                    }
            }

            PrimaryButton(title: "Send reset link") {
                sent = true
            }
        }
    }

    private var successCard: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            HStack(spacing: PulseSpacing.s) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(PulseColor.success)
                MicroLabel("Sent")
            }
            Text("Check your inbox at \(email.isEmpty ? "your email" : email).")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text)
            Text("If you don't see it in 60 seconds, check spam or try again.")
                .font(PulseFont.bodySmall)
                .foregroundStyle(PulseColor.text2)
            GhostButton(title: "Back to sign in") { dismiss() }
                .padding(.top, PulseSpacing.m)
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }
}
