//
//  Workout.swift
//  PULSE
//
//  A planned or in-progress training session. Holds an ordered list of
//  exercise blocks, each with its own set list.
//

import Foundation

struct WorkoutBlock: Identifiable, Codable, Hashable {
    let id: UUID
    let exercise: Exercise
    var sets: [WorkoutSet]

    init(id: UUID = UUID(), exercise: Exercise, sets: [WorkoutSet]) {
        self.id = id
        self.exercise = exercise
        self.sets = sets
    }
}

struct Workout: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var subtitle: String
    var coachNote: String
    var estimatedMinutes: Int
    var rpeTarget: Double
    var mood: String   // PhotoMood raw
    var blocks: [WorkoutBlock]
    var date: Date

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        coachNote: String,
        estimatedMinutes: Int,
        rpeTarget: Double,
        mood: String = "bench",
        blocks: [WorkoutBlock],
        date: Date = .now
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.coachNote = coachNote
        self.estimatedMinutes = estimatedMinutes
        self.rpeTarget = rpeTarget
        self.mood = mood
        self.blocks = blocks
        self.date = date
    }

    var totalLifts: Int { blocks.count }
}

struct PersonalRecord: Identifiable, Codable, Hashable {
    let id: UUID
    let exerciseName: String
    let value: String     // formatted: "152.5" or "21:08"
    let unit: String      // "kg", "reps", "" for time
    let date: Date

    init(id: UUID = UUID(), exerciseName: String, value: String, unit: String, date: Date) {
        self.id = id
        self.exerciseName = exerciseName
        self.value = value
        self.unit = unit
        self.date = date
    }
}

struct ReadinessSnapshot: Codable, Hashable {
    var recovery: Int       // 0…100
    var recoveryDeltaFromAvg: Int
    var readiness: Int      // 0…100
    var hrvMs: Int
    var restingHRBpm: Int
}
