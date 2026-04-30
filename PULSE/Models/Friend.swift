//
//  Friend.swift
//  PULSE
//
//  Lightweight social model — enough to drive a leaderboard / nearby strip.
//

import Foundation

struct Friend: Identifiable, Hashable, Codable {
    let id: UUID
    let name: String
    let handle: String
    let avatarMood: String      // PhotoMood raw — placeholder until avatars exist
    let weeklyVolumeKg: Int
    let streakDays: Int
    let kmAway: Double?         // nil if not in a discoverable location
    let badge: String?          // "Active Runner", "Marathon Runner", ...

    init(
        id: UUID = UUID(),
        name: String,
        handle: String,
        avatarMood: String = "iron",
        weeklyVolumeKg: Int,
        streakDays: Int,
        kmAway: Double? = nil,
        badge: String? = nil
    ) {
        self.id = id
        self.name = name
        self.handle = handle
        self.avatarMood = avatarMood
        self.weeklyVolumeKg = weeklyVolumeKg
        self.streakDays = streakDays
        self.kmAway = kmAway
        self.badge = badge
    }
}
