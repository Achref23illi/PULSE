//
//  SignUpView.swift
//  PULSE
//
//  Account creation. Captures name + email + password.
//

import SwiftUI

struct SignUpView: View {

    var onAuthenticated: (String) -> Void
    var onBackToSignIn: () -> Void

    @Environment(User.self) private var user
    @Environment(\.pulseAccent) private var accent

    @State private var name: String = "Achraf Dev"
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var loading = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                header
                form
                actions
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
            AISignature(state: .listening, size: 36)
            Text("Let's get you set up.")
                .font(.system(size: 32, weight: .semibold))
                .tracking(-0.6)
                .foregroundStyle(PulseColor.text)
            Text("Two minutes for the basics. The coach calibrates the rest.")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text2)
        }
    }

    private var form: some View {
        VStack(spacing: PulseSpacing.l) {
            field(label: "Your name", text: $name, secure: false, content: .name)
            field(label: "Email", text: $email, secure: false, content: .emailAddress)
            field(label: "Password", text: $password, secure: true, content: .newPassword)
            HStack(spacing: 6) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 10))
                Text("Min 8 chars · 1 number · 1 symbol")
                    .font(.system(size: 11, design: .monospaced))
            }
            .foregroundStyle(PulseColor.text3)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func field(label: String, text: Binding<String>, secure: Bool, content: UITextContentType) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel(label)
            Group {
                if secure {
                    SecureField("", text: text)
                } else {
                    TextField("", text: text)
                        .textInputAutocapitalization(content == .emailAddress ? .never : .words)
                        .keyboardType(content == .emailAddress ? .emailAddress : .default)
                }
            }
            .font(PulseFont.bodyLarge)
            .foregroundStyle(PulseColor.text)
            .textContentType(content)
            .padding(.bottom, PulseSpacing.sm)
            .overlay(alignment: .bottom) {
                Rectangle().fill(PulseColor.border).frame(height: 1)
            }
        }
    }

    private var actions: some View {
        VStack(spacing: PulseSpacing.l) {
            PrimaryButton(title: loading ? "Creating…" : "Create account", isLoading: loading) {
                Task {
                    loading = true
                    try? await Task.sleep(for: .milliseconds(800))
                    user.signIn(email: email.isEmpty ? "achraf@pulse.app" : email, name: name)
                    loading = false
                    onAuthenticated(email.isEmpty ? "achraf@pulse.app" : email)
                }
            }
            Button(action: onBackToSignIn) {
                HStack(spacing: 4) {
                    Text("Already have an account?")
                        .foregroundStyle(PulseColor.text2)
                    Text("Sign in")
                        .foregroundStyle(accent.color)
                }
                .font(.system(size: 12, weight: .medium))
                .frame(maxWidth: .infinity)
            }
        }
    }
}
