//
//  Goal.swift
//  PULSE
//
//  Long-running and short-term goals tracked across the app.
//

import Foundation

enum GoalCadence: String, Codable {
    case daily, weekly, monthly, allTime
}

struct Goal: Identifiable, Hashable, Codable {
    let id: UUID
    let title: String
    let detail: String
    let cadence: GoalCadence
    let progress: Double   // 0…1
    let current: String    // formatted current value
    let target: String     // formatted target value
    let icon: String       // SF Symbol

    init(
        id: UUID = UUID(),
        title: String,
        detail: String,
        cadence: GoalCadence,
        progress: Double,
        current: String,
        target: String,
        icon: String
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.cadence = cadence
        self.progress = progress
        self.current = current
        self.target = target
        self.icon = icon
    }
}

struct Achievement: Identifiable, Hashable, Codable {
    let id: UUID
    let title: String
    let detail: String
    let date: Date
    let icon: String
    let isUnlocked: Bool
    let rarity: Rarity

    enum Rarity: String, Codable {
        case common, rare, legendary
    }

    init(
        id: UUID = UUID(),
        title: String,
        detail: String,
        date: Date,
        icon: String,
        isUnlocked: Bool = true,
        rarity: Rarity = .common
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.date = date
        self.icon = icon
        self.isUnlocked = isUnlocked
        self.rarity = rarity
    }
}
