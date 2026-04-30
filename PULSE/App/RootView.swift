//
//  RootView.swift
//  PULSE
//
//  Routes between Splash → Auth → Onboarding → TabRoot. Honours the user's
//  theme preference (system / dark / light) at the root.
//

import SwiftUI

struct RootView: View {

    @Environment(User.self) private var user
    @State private var showsSplash = true

    #if DEBUG
    @State private var showsGallery = false
    #endif

    var body: some View {
        ZStack {
            if showsSplash {
                splash
                    .transition(.opacity)
            } else if !user.isSignedIn {
                AuthFlowView {
                    user.isSignedIn = true
                }
                .transition(.opacity)
            } else if !user.hasCompletedOnboarding {
                OnboardingFlowView { completed in
                    user.name = completed.name
                    user.goal = completed.goal
                    user.baseline = completed.baseline
                    user.equipment = completed.equipment
                    user.trainingDaysPerWeek = completed.trainingDaysPerWeek
                    user.coachStyle = completed.coachStyle
                    user.hasGrantedMicrophonePermission = completed.hasGrantedMicrophonePermission
                    user.hasGrantedNotifications = completed.hasGrantedNotifications
                    user.hasCompletedOnboarding = true
                }
                .transition(.opacity)
            } else {
                TabRootView()
                    .transition(.opacity)
            }
        }
        .preferredColorScheme(user.theme.colorScheme)
        .animation(PulseMotion.standard, value: showsSplash)
        .animation(PulseMotion.standard, value: user.isSignedIn)
        .animation(PulseMotion.standard, value: user.hasCompletedOnboarding)
        .task {
            try? await Task.sleep(for: .milliseconds(700))
            showsSplash = false
        }
        #if DEBUG
        .sheet(isPresented: $showsGallery) {
            DesignSystemGalleryView()
        }
        #endif
    }

    private var splash: some View {
        ZStack {
            PulseColor.bg.ignoresSafeArea()
            VStack(spacing: PulseSpacing.l) {
                AISignature(state: .idle, size: 64)
                Text("PULSE")
                    .font(PulseFont.title2)
                    .tracking(8)
                    .foregroundStyle(PulseColor.text)
            }
            #if DEBUG
            .onLongPressGesture(minimumDuration: 0.7) {
                showsGallery = true
            }
            #endif
        }
    }
}

#Preview("Auth → Onboarding → Tabs · dark") {
    RootView()
        .environment(User())
        .preferredColorScheme(.dark)
}

#Preview("Tabs · light") {
    let user = User()
    user.isSignedIn = true
    user.hasCompletedOnboarding = true
    user.theme = .light
    return RootView()
        .environment(user)
        .preferredColorScheme(.light)
}
