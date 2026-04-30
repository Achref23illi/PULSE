//
//  PulseWorkoutAttributes.swift
//  PULSE
//
//  Shared between the main app target and the Widget Extension target.
//  Defines the static attributes (workout title) and dynamic content state
//  (current exercise, set X/Y, rest timer) for the Live Activity.
//
//  IMPORTANT: this file MUST be added to BOTH targets — main app + widget
//  extension — so encoder/decoder agree on the type.
//

import ActivityKit
import Foundation

struct PulseWorkoutAttributes: ActivityAttributes {
    public typealias WorkoutStatus = ContentState

    public struct ContentState: Codable, Hashable {
        var exerciseName: String
        var setIndex: Int
        var totalSets: Int
        var isResting: Bool
        var restRemaining: Int
        var targetWeightKg: Double
        var targetReps: Int

        var setLabel: String { "\(setIndex + 1) / \(totalSets)" }
    }

    var workoutTitle: String
}
