//
//  AuthFlowView.swift
//  PULSE
//
//  Routes between Welcome → Sign in / Sign up / Forgot / Verify.
//

import SwiftUI

enum AuthRoute: Hashable {
    case signIn
    case signUp
    case choosePlan(String)
    case forgotPassword
    case verifyEmail(String)
}

struct AuthFlowView: View {

    var onAuthenticated: () -> Void
    @State private var path: [AuthRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            WelcomeView(
                onSignIn: { path.append(.signIn) },
                onSignUp: { path.append(.signUp) }
            )
            .navigationDestination(for: AuthRoute.self) { route in
                switch route {
                case .signIn:
                    SignInView(
                        onForgot: { path.append(.forgotPassword) },
                        onSignUp: { path.append(.signUp) },
                        onAuthenticated: onAuthenticated
                    )
                case .signUp:
                    SignUpView(
                        onAuthenticated: { email in
                            path.append(.choosePlan(email))
                        },
                        onBackToSignIn: { path.append(.signIn) }
                    )
                case .choosePlan(let email):
                    ChoosePlanView { _ in
                        path.append(.verifyEmail(email))
                    }
                case .forgotPassword:
                    ForgotPasswordView()
                case .verifyEmail(let email):
                    VerifyEmailView(email: email, onVerified: onAuthenticated)
                }
            }
        }
    }
}
