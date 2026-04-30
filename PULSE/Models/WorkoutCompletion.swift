//
//  WorkoutCompletion.swift
//  PULSE
//
//  Summary of a finished workout — passed to WorkoutCompletionView.
//

import Foundation

struct WorkoutCompletion: Identifiable, Hashable {
    let id = UUID()
    let workoutTitle: String
    let durationSeconds: Int
    let totalSets: Int
    let totalReps: Int
    let totalVolumeKg: Double
    let avgRPE: Double
    let avgHRBpm: Int
    let calories: Int
    let prsHit: [String]      // exercise names
    let date: Date

    var durationFormatted: String {
        let m = durationSeconds / 60
        let s = durationSeconds % 60
        return String(format: "%d:%02d", m, s)
    }
}
