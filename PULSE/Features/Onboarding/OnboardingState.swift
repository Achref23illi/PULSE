//
//  OnboardingState.swift
//  PULSE
//

import SwiftUI

enum OnboardingStep: Hashable {
    case goal
    case baseline
    case calibrate
    case permissions
    case health
    case notifications
    case equipment
    case schedule
    case coachStyle
    case allSet
}

@Observable
@MainActor
final class OnboardingState {

    var path: [OnboardingStep] = []
    var draft = User()

    var onCompletion: ((User) -> Void)?

    func next(after step: OnboardingStep?) {
        switch step {
        case .none:           path.append(.goal)
        case .goal:           path.append(.baseline)
        case .baseline:       path.append(.calibrate)
        case .calibrate:      path.append(.permissions)
        case .permissions:    path.append(.health)
        case .health:         path.append(.notifications)
        case .notifications:  path.append(.equipment)
        case .equipment:      path.append(.schedule)
        case .schedule:       path.append(.coachStyle)
        case .coachStyle:     path.append(.allSet)
        case .allSet:         complete()
        }
    }

    /// Legacy alias from the older 4-step flow.
    func advance(from step: OnboardingStep?) { next(after: step) }

    func complete() {
        draft.hasCompletedOnboarding = true
        onCompletion?(draft)
    }

    func requestMicrophone() async {
        let result = await MicrophonePermission.request()
        draft.hasGrantedMicrophonePermission = (result == .granted)
    }
}
