//
//  User.swift
//  PULSE
//
//  User profile + onboarding-captured baseline + theme preference.
//

import Foundation
import SwiftUI

enum TrainingGoal: String, CaseIterable, Codable, Identifiable {
    case strength, endurance, recovery
    var id: String { rawValue }

    var title: String {
        switch self {
        case .strength:  return "Strength"
        case .endurance: return "Endurance"
        case .recovery:  return "Recovery"
        }
    }

    var subtitle: String {
        switch self {
        case .strength:  return "Build force, lift heavier"
        case .endurance: return "Move further, breathe easier"
        case .recovery:  return "Train less, adapt more"
        }
    }

    var stepNumber: Int {
        switch self {
        case .strength:  return 1
        case .endurance: return 2
        case .recovery:  return 3
        }
    }
}

struct UserBaseline: Codable, Equatable {
    var bodyweightKg: Int = 82
    var heightCm: Int = 178
    var trainingAgeYears: Int = 7
}

enum ThemePreference: String, CaseIterable, Codable, Identifiable {
    case system, dark, light
    var id: String { rawValue }
    var label: String {
        switch self {
        case .system: return "System"
        case .dark:   return "Dark"
        case .light:  return "Light"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .dark:   return .dark
        case .light:  return .light
        }
    }
}

@Observable
final class User {
    var name: String = "Achraf Dev"
    var email: String = "achraf@pulse.app"
    var goal: TrainingGoal? = nil
    var baseline: UserBaseline = UserBaseline()
    var hasCompletedOnboarding: Bool = false
    var hasGrantedMicrophonePermission: Bool = false
    var hasGrantedHealthKit: Bool = false
    var hasGrantedNotifications: Bool = false
    var equipment: Set<String> = ["Barbell", "Dumbbells", "Pull-up bar"]
    var trainingDaysPerWeek: Int = 4
    var coachStyle: String = "Direct"
    var isSignedIn: Bool = false
    var theme: ThemePreference = .dark

    /// Single-tap sign-in for dev / demo. Replace with real auth in a later phase.
    func signIn(email: String, name: String) {
        self.email = email
        self.name = name
        self.isSignedIn = true
    }

    func signOut() {
        isSignedIn = false
        hasCompletedOnboarding = false
    }
}
