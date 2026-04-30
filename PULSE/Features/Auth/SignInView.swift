//
//  SignInView.swift
//  PULSE
//
//  Email + password sign in, plus Apple / Google quick paths.
//

import SwiftUI

struct SignInView: View {

    var onForgot: () -> Void
    var onSignUp: () -> Void
    var onAuthenticated: () -> Void

    @Environment(User.self) private var user
    @Environment(\.pulseAccent) private var accent

    @State private var email: String = "achraf@pulse.app"
    @State private var password: String = ""
    @State private var loading = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                header
                providers
                divider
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
            AISignature(state: .idle, size: 36)
            Text("Welcome back.")
                .font(.system(size: 32, weight: .semibold))
                .tracking(-0.6)
                .foregroundStyle(PulseColor.text)
            Text("Sign in to pick up where you left off.")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text2)
        }
    }

    private var providers: some View {
        VStack(spacing: PulseSpacing.s) {
            providerButton(label: "Continue with Apple", icon: "applelogo")
            providerButton(label: "Continue with Google", icon: "g.circle.fill")
        }
    }

    private func providerButton(label: String, icon: String) -> some View {
        Button {
            user.signIn(email: "achraf@pulse.app", name: "Achraf Dev")
            onAuthenticated()
        } label: {
            HStack {
                Image(systemName: icon)
                Text(label)
            }
            .font(.system(size: 15, weight: .semibold))
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .foregroundStyle(PulseColor.text)
    }

    private var divider: some View {
        HStack(spacing: PulseSpacing.s) {
            Rectangle().fill(PulseColor.border).frame(height: 1)
            Text("OR")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(0.5)
                .foregroundStyle(PulseColor.text3)
            Rectangle().fill(PulseColor.border).frame(height: 1)
        }
    }

    private var form: some View {
        VStack(spacing: PulseSpacing.l) {
            field(label: "Email", text: $email, secure: false, contentType: .emailAddress)
            field(label: "Password", text: $password, secure: true, contentType: .password)
        }
    }

    private func field(label: String, text: Binding<String>, secure: Bool, contentType: UITextContentType) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel(label)
            Group {
                if secure {
                    SecureField("", text: text)
                } else {
                    TextField("", text: text)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                }
            }
            .font(PulseFont.bodyLarge)
            .foregroundStyle(PulseColor.text)
            .textContentType(contentType)
            .padding(.bottom, PulseSpacing.sm)
            .overlay(alignment: .bottom) {
                Rectangle().fill(PulseColor.border).frame(height: 1)
            }
        }
    }

    private var actions: some View {
        VStack(spacing: PulseSpacing.l) {
            PrimaryButton(title: loading ? "Signing in…" : "Sign in", isLoading: loading) {
                Task {
                    loading = true
                    try? await Task.sleep(for: .milliseconds(700))
                    user.signIn(email: email, name: "Achraf Dev")
                    loading = false
                    onAuthenticated()
                }
            }
            HStack {
                Button("Forgot password?", action: onForgot)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(PulseColor.text2)
                Spacer()
                Button {
                    onSignUp()
                } label: {
                    HStack(spacing: 4) {
                        Text("New here?")
                            .foregroundStyle(PulseColor.text2)
                        Text("Sign up")
                            .foregroundStyle(accent.color)
                    }
                }
                .font(.system(size: 12, weight: .medium))
            }
        }
    }
}
