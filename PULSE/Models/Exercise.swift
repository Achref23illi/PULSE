//
//  Exercise.swift
//  PULSE
//
//  Movement metadata. The library holds many of these; a Workout references
//  them by id.
//

import Foundation

enum MuscleGroup: String, Codable, CaseIterable, Identifiable {
    case chest, back, shoulders, quads, posterior, core, conditioning
    var id: String { rawValue }
    var label: String { rawValue.uppercased() }
}

enum ExercisePattern: String, Codable, CaseIterable {
    case push, pull, legs, core, conditioning
    var label: String { rawValue.uppercased() }
}

struct Exercise: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let primaryMuscle: MuscleGroup
    let pattern: ExercisePattern
    /// Maps to a `PhotoMood` for the placeholder until real media exists.
    let mood: String

    init(
        id: UUID = UUID(),
        name: String,
        primaryMuscle: MuscleGroup,
        pattern: ExercisePattern,
        mood: String = "iron"
    ) {
        self.id = id
        self.name = name
        self.primaryMuscle = primaryMuscle
        self.pattern = pattern
        self.mood = mood
    }
}
