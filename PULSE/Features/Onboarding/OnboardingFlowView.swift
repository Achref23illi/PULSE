//
//  OnboardingFlowView.swift
//  PULSE
//

import SwiftUI

struct OnboardingFlowView: View {

    @State private var state = OnboardingState()
    @Environment(User.self) private var hostUser
    var onCompletion: (User) -> Void

    var body: some View {
        NavigationStack(path: $state.path) {
            ColdOpenView()
                .navigationDestination(for: OnboardingStep.self) { step in
                    switch step {
                    case .goal:           GoalSelectionView()
                    case .baseline:       BaselineView()
                    case .calibrate:      CalibrateView()
                    case .permissions:    PermissionsOverviewView { state.next(after: .permissions) }
                    case .health:         HealthKitConnectView { state.next(after: .health) }
                    case .notifications:  NotificationsConsentView { state.next(after: .notifications) }
                    case .equipment:      EquipmentSetupView { state.next(after: .equipment) }
                    case .schedule:       SchedulePreferencesView { state.next(after: .schedule) }
                    case .coachStyle:     CoachPersonalityView { state.next(after: .coachStyle) }
                    case .allSet:         AllSetView { state.next(after: .allSet) }
                    }
                }
        }
        .environment(state)
        .environment(hostUser)
        .onAppear {
            // Seed the draft from the live host user so equipment / coach
            // style edits inside onboarding actually stick.
            state.draft = hostUser
            state.onCompletion = onCompletion
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    OnboardingFlowView { _ in }
        .environment(User())
}
