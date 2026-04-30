//
//  Activity.swift
//  PULSE
//
//  Day-level activity metrics — what HealthKit will eventually feed.
//

import Foundation

struct ActivitySnapshot: Identifiable, Hashable, Codable {
    let id: UUID
    let date: Date
    var heartRateBpm: Int
    var heartRateSeries: [Int]      // sparkline
    var steps: Int
    var calories: Int
    var caloriesGoal: Int
    var waterLiters: Double
    var waterGoal: Double
    var sleepHours: Double
    var sleepGoal: Double
    var activeMinutes: Int
    var activeMinutesGoal: Int

    init(
        id: UUID = UUID(),
        date: Date,
        heartRateBpm: Int,
        heartRateSeries: [Int],
        steps: Int,
        calories: Int,
        caloriesGoal: Int = 2400,
        waterLiters: Double,
        waterGoal: Double = 3.0,
        sleepHours: Double,
        sleepGoal: Double = 8,
        activeMinutes: Int,
        activeMinutesGoal: Int = 60
    ) {
        self.id = id
        self.date = date
        self.heartRateBpm = heartRateBpm
        self.heartRateSeries = heartRateSeries
        self.steps = steps
        self.calories = calories
        self.caloriesGoal = caloriesGoal
        self.waterLiters = waterLiters
        self.waterGoal = waterGoal
        self.sleepHours = sleepHours
        self.sleepGoal = sleepGoal
        self.activeMinutes = activeMinutes
        self.activeMinutesGoal = activeMinutesGoal
    }
}

struct DailyCaloriesEntry: Identifiable, Hashable {
    let id = UUID()
    let weekday: String   // "Mon"
    let calories: Int
    let isToday: Bool
}
