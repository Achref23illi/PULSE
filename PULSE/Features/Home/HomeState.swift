//
//  HomeState.swift
//  PULSE
//
//  @Observable state for the Home / Today tab. Holds the recommended
//  workout, readiness snapshot, and PRs. In Phase 4 these are read from
//  MockData; later phases will resolve them from SwiftData + Claude.
//

import Foundation

@Observable
@MainActor
final class HomeState {

    var workout: Workout = MockData.todaysWorkout
    var readiness: ReadinessSnapshot = MockData.readiness
    var prs: [PersonalRecord] = MockData.recentPRs

    var greeting: String { greet(for: Date.now) }
    var dateLabel: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE · MMM d"
        return f.string(from: .now).uppercased()
    }

    /// Async refresh — fakes a delay so the pull-to-refresh indicator
    /// gets a chance to show its analyzing animation.
    func refresh() async {
        try? await Task.sleep(for: .milliseconds(900))
        // No real fetch yet; in Phase 6 this calls AIClient.regenerateRecommendations().
    }

    private func greet(for date: Date) -> String {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 0..<5:   return "Late night,"
        case 5..<12:  return "Good morning,"
        case 12..<17: return "Afternoon,"
        case 17..<22: return "Good evening,"
        default:      return "Late,"
        }
    }
}
