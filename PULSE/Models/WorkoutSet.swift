//
//  WorkoutSet.swift
//  PULSE
//
//  A single prescribed or logged set. Targets capture intent (weight, reps,
//  RPE); `loggedAt` and `actualReps` are filled during the live workout.
//

import Foundation

struct WorkoutSet: Identifiable, Codable, Hashable {
    let id: UUID
    var targetWeightKg: Double
    var targetReps: Int
    var targetRPE: Double?

    var actualWeightKg: Double?
    var actualReps: Int?
    var actualRPE: Double?
    var loggedAt: Date?

    /// Rest target in seconds (for the timer following this set).
    var restSeconds: Int

    init(
        id: UUID = UUID(),
        targetWeightKg: Double,
        targetReps: Int,
        targetRPE: Double? = nil,
        restSeconds: Int = 90
    ) {
        self.id = id
        self.targetWeightKg = targetWeightKg
        self.targetReps = targetReps
        self.targetRPE = targetRPE
        self.restSeconds = restSeconds
    }

    var isLogged: Bool { loggedAt != nil }
}
