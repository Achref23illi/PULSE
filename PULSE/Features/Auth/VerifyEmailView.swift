//
//  VerifyEmailView.swift
//  PULSE
//
//  6-digit OTP entry.
//

import SwiftUI

struct VerifyEmailView: View {

    let email: String
    var onVerified: () -> Void
    @Environment(\.pulseAccent) private var accent

    @State private var digits: [String] = Array(repeating: "", count: 6)
    @FocusState private var focusedIndex: Int?

    private var code: String { digits.joined() }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                header
                otpField
                resend
                PrimaryButton(title: "Verify") {
                    onVerified()
                }
                .disabled(code.count < 6)
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.xl3)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { focusedIndex = 0 }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            AISignature(state: .listening, size: 32)
            Text("Verify your email.")
                .font(.system(size: 28, weight: .semibold))
                .tracking(-0.5)
                .foregroundStyle(PulseColor.text)
            Text("We sent a 6-digit code to \(email).")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text2)
        }
    }

    private var otpField: some View {
        HStack(spacing: PulseSpacing.s) {
            ForEach(0..<6, id: \.self) { i in
                TextField("", text: $digits[i])
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .focused($focusedIndex, equals: i)
                    .multilineTextAlignment(.center)
                    .font(.system(size: 22, weight: .semibold, design: .monospaced))
                    .foregroundStyle(PulseColor.text)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(PulseColor.card)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(focusedIndex == i ? accent.color : PulseColor.border, lineWidth: 1)
                    )
                    .onChange(of: digits[i]) { _, new in
                        if new.count > 1 { digits[i] = String(new.prefix(1)) }
                        if !new.isEmpty, i < 5 { focusedIndex = i + 1 }
                        else if new.isEmpty, i > 0 { focusedIndex = i - 1 }
                    }
            }
        }
    }

    private var resend: some View {
        HStack(spacing: 4) {
            Text("Didn't get it?")
                .foregroundStyle(PulseColor.text2)
            Button("Resend code") {
                digits = Array(repeating: "", count: 6)
                focusedIndex = 0
            }
            .foregroundStyle(accent.color)
        }
        .font(.system(size: 12, weight: .medium))
        .frame(maxWidth: .infinity)
    }
}
